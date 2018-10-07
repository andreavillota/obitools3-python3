#cython: language_level=3

from obitools3.apps.progress cimport ProgressBar  # @UnresolvedImport
from obitools3.dms import DMS
from obitools3.dms.view import RollbackException
from obitools3.dms.view.typed_view.view_NUC_SEQS cimport View_NUC_SEQS
from obitools3.dms.column.column cimport Column, Column_line
from obitools3.apps.optiongroups import addSequenceInputOption, addMinimalOutputOption
from obitools3.uri.decode import open_uri
from obitools3.apps.config import logger
from obitools3.align._freeendgapfm import FreeEndGapFullMatch
from obitools3.dms.obiseq cimport Nuc_Seq
from obitools3.dms.capi.obitypes cimport OBI_SEQ, OBI_QUAL

from functools import reduce, cmp_to_key
import math
import sys


REVERSE_SEQ_COLUMN_NAME = b"REVERSE_SEQUENCE"
REVERSE_QUALITY_COLUMN_NAME = b"REVERSE_QUALITY"


__title__="Assigns sequence records to the corresponding experiment/sample based on DNA tags and primers"


def addOptions(parser):

    addSequenceInputOption(parser)
    addMinimalOutputOption(parser)
 
    group = parser.add_argument_group('obi ngsfilter specific options')

    group.add_argument('-t','--info-view',
                     action="store", dest="ngsfilter:info_view",
                     metavar="<URI>",
                     type=str,
                     default=None,
                     help="URI to the view containing the samples definition (with tags, primers, sample names,...)")

#     group.add_argument('-F', '--forward-reads',
#                      action="store", dest="ngsfilter:forward",
#                      metavar="<URI>",
#                      default=None,
#                      type=str,
#                      help="URI to the forward reads if the paired-end reads haven't been aligned yet")

    group.add_argument('-R', '--reverse-reads',
                     action="store", dest="ngsfilter:reverse",
                     metavar="<URI>",
                     default=None,
                     type=str,
                     help="URI to the reverse reads if the paired-end reads haven't been aligned yet")

    group.add_argument('-u','--unidentified',
                     action="store", dest="ngsfilter:unidentified",
                     metavar="<URI>",
                     type=str,
                     default=None,
                     help="URI to the view used to store the sequences unassigned to any sample")
    
    group.add_argument('-e','--error',
                     action="store", dest="ngsfilter:error",
                     metavar="###",
                     type=int,
                     default=2,
                     help="Number of errors allowed for matching primers [default = 2]")


class Primer:
    
    collection={}
    
    def __init__(self, sequence, taglength, direct=True, error=2, verbose=False):
        '''
            
        @param sequence:
        @type sequence:
        @param direct:
        @type direct:
        '''
        
        assert sequence not in Primer.collection        \
            or Primer.collection[sequence]==taglength,  \
            "Primer %s must always be used with tags of the same length" % sequence
            
        Primer.collection[sequence]=taglength
        
        self.raw=sequence
        self.sequence = Nuc_Seq(b"primer", sequence)        
        self.lseq = len(self.sequence)
        self.align=FreeEndGapFullMatch()
        self.align.match=4
        self.align.mismatch=-2
        self.align.opengap=-2
        self.align.extgap=-2
        self.error=error
        self.minscore = (self.lseq-error) * self.align.match + error * self.align.mismatch
        self.taglength=taglength
        self.align.seqB=self.sequence
        self.direct = direct
        self.verbose=verbose
        
    def reverse_complement(self):
        p = Primer(self.raw,
                  self.taglength,
                  not self.direct,verbose=self.verbose,
                  error=self.error)
        p.sequence=p.sequence.reverse_complement
        p.align.seqB=p.sequence
        return p
    
    def __hash__(self):
        return hash(str(self.raw))
    
    def __eq__(self,primer):
        return self.raw==primer.raw 
    
    def __call__(self,sequence):
        if len(sequence) <= self.lseq:
            return None
        
        self.align.seqA=sequence
        ali=self.align()

        if ali.score >= self.minscore:
            score = ali.score
            start = ali[1].gaps[0][1]
            end = len(ali[1])-ali[1].gaps[-1][1]
            if self.taglength is not None:
                if self.sequence.revcomp:
                    if (len(sequence)-end) >= self.taglength:
                        tag = sequence.clone()
                        tag = tag[end:end+self.taglength]
                        tag = tag.reverse_complement.seq
                    else:
                        tag=None
                else:
                    if start >= self.taglength:
                        tag = sequence.clone()
                        tag = tag[start - self.taglength:start].seq
                    else:
                        tag=None
            else:
                tag=None
                
            return score,start,end,tag

        return None 
    
    def __str__(self):
        return "%s: %s" % ({True:'D',False:'R'}[self.direct],self.raw)
    
    __repr__=__str__


cdef dict read_info_view(info_view, error=2, verbose=False, not_aligned=False):
    infos = {}
    for p in info_view:
        forward=Primer(p[b'forward_primer'],
                       len(p[b'forward_tag']) if p[b'forward_tag']!=b'-' else None,
                       True,
                       error=error,verbose=verbose)
        
        fp = infos.get(forward,{})
        infos[forward]=fp
        
        reverse=Primer(p[b'reverse_primer'],
                       len(p[b'reverse_tag']) if p[b'reverse_tag']!=b'-' else None,
                       False,
                       error=error,verbose=verbose)

        rp = infos.get(reverse,{})
        infos[reverse]=rp
        
        if not_aligned:
            dpp=fp.get(reverse,{})
            fp[reverse]=dpp
            
            rpp=rp.get(forward,{})
            rp[forward]=rpp
        
        else:
            cf=forward.reverse_complement()
            cr=reverse.reverse_complement()
            
            dpp=fp.get(cr,{})
            fp[cr]=dpp
             
            rpp=rp.get(cf,{})
            rp[cf]=rpp

        tags = (p[b'forward_tag'] if p[b'forward_tag']!=b'-' else None,
                p[b'reverse_tag'] if p[b'reverse_tag']!=b'-' else None)
        
        assert tags not in dpp, \
               "Tag pair %s is already used with primer pairs: (%s,%s)" % (str(tags),forward,reverse)
        
        # Save additional data
        special_keys = [b'forward_primer', b'reverse_primer', b'forward_tag', b'reverse_tag']
        data={}
        for key in p:
            if key not in special_keys:
                data[key] = p[key]
                            
        dpp[tags] = data
        rpp[tags] = data
        
    return infos
    

cdef tuple annotate(sequences, infos, verbose=False):
        
    def sortMatch(m1, m2):
        if m1[1] is None and m2[1] is None:
            return 0
        
        if m1[1] is None:
            return 1
        
        if m2[1] is None:
            return -1
        
        return (m1[1][1] > m2[1][2]) - (m1[1][1] < m2[1][2])
    
    not_aligned = len(sequences) > 1
    sequenceF = sequences[0]
    sequenceR = None
    if not not_aligned: 
        final_sequence = sequenceF
    else:
        final_sequence = sequenceF.clone()   # TODO maybe not cloning and then deleting quality tags is more efficient

    if not_aligned:
        sequenceR = sequences[1]
        final_sequence[REVERSE_SEQ_COLUMN_NAME] = sequenceR.seq
        final_sequence[REVERSE_QUALITY_COLUMN_NAME] = sequenceR.quality

    for seq in sequences:
        if hasattr(seq, "quality_array"): 
            q = -reduce(lambda x,y:x+y,(math.log10(z) for z in seq.quality_array),0)/len(seq.quality_array)*10
            seq[b'avg_quality']=q
            q = -reduce(lambda x,y:x+y,(math.log10(z) for z in seq.quality_array[0:10]),0)
            seq[b'head_quality']=q
            if len(seq.quality_array[10:-10]) :
                q = -reduce(lambda x,y:x+y,(math.log10(z) for z in seq.quality_array[10:-10]),0)/len(seq.quality_array[10:-10])*10
                seq[b'mid_quality']=q
            q = -reduce(lambda x,y:x+y,(math.log10(z) for z in seq.quality_array[-10:]),0)
            seq[b'tail_quality']=q
    
    # Try direct matching:
    directmatch = None
    first_matched_seq = None
    second_matched_seq = None
    for seq in sequences:
        for p in infos:
            directmatch = (p, p(seq))
            if directmatch[1] is not None:
                break
        if directmatch[1] is not None:
            first_matched_seq = seq
            if id(first_matched_seq) == id(sequenceF) and not_aligned:
                second_matched_seq = sequenceR
            else:
                second_matched_seq = sequenceF
            break
    if directmatch[1] is None:
        directmatch = None
   
    if directmatch is None:
        final_sequence[b'error']=b'No primer match'
        return False, final_sequence
        
    match = first_matched_seq[directmatch[1][1]:directmatch[1][2]]
    
    if not not_aligned:
        final_sequence[b'seq_length_ori']=len(final_sequence)
    
    if not not_aligned or id(first_matched_seq) == id(sequenceF):
        final_sequence = final_sequence[directmatch[1][2]:]
    else:
        cut_seq = sequenceR[directmatch[1][2]:]
        final_sequence[REVERSE_SEQ_COLUMN_NAME] = cut_seq.seq
        final_sequence[REVERSE_QUALITY_COLUMN_NAME] = cut_seq.quality
    
    if directmatch[0].direct:
        final_sequence[b'direction']=b'forward'
        final_sequence[b'forward_score']=directmatch[1][0]
        final_sequence[b'forward_primer']=directmatch[0].raw
        final_sequence[b'forward_match']=match.seq
        
    else:
        final_sequence[b'direction']=b'reverse'
        final_sequence[b'reverse_score']=directmatch[1][0]
        final_sequence[b'reverse_primer']=directmatch[0].raw
        final_sequence[b'reverse_match']=match.seq

    infos = infos[directmatch[0]]

    # Try reverse matching on the other sequence:
    for p in infos:
         reversematch = (p, p(second_matched_seq))
    
    if reversematch[1] is None and not_aligned:
        # Try matching on the same sequence than the first match
        reverse_p = p.reverse_complement()
        reversematch = (reverse_p, reverse_p(first_matched_seq))
        
    if reversematch[1] is None:
        reversematch = None
    
    if reversematch is None and None not in infos:
        if directmatch[0].direct:
            message = b'No reverse primer match'
        else:
            message = b'No direct primer match'
        final_sequence[b'error']=message
        return False, final_sequence
    
    if reversematch is None:
        final_sequence[b'status']=b'partial'
        
        if directmatch[0].direct:
            tags=(directmatch[1][3],None)
        else:
            tags=(None,directmatch[1][3])
            
        samples = infos[None]
        
    else:
        final_sequence[b'status']=b'full'
        
        match = second_matched_seq[reversematch[1][1]:reversematch[1][2]]
        match = match.reverse_complement
        
        if not not_aligned or id(second_matched_seq) == id(sequenceF):
            final_sequence = final_sequence[0:reversematch[1][1]]
        else:
            cut_seq = sequenceR[reversematch[1][2]:]
            final_sequence[REVERSE_SEQ_COLUMN_NAME] = cut_seq.seq
            final_sequence[REVERSE_QUALITY_COLUMN_NAME] = cut_seq.quality
        
        if directmatch[0].direct:
            tags=(directmatch[1][3], reversematch[1][3])
            final_sequence[b'reverse_score'] = reversematch[1][0]
            final_sequence[b'reverse_primer'] = reversematch[0].raw
            final_sequence[b'reverse_match'] = match.seq
        
        else:
            tags=(reversematch[1][3], directmatch[1][3])
            final_sequence[b'forward_score'] = reversematch[1][0]
            final_sequence[b'forward_primer'] = reversematch[0].raw
            final_sequence[b'forward_match'] = match.seq
                
        if tags[0] is not None:
            final_sequence[b'forward_tag'] = tags[0]
        if tags[1] is not None:
            final_sequence[b'reverse_tag'] = tags[1]

        samples = infos[reversematch[0]]
        
    if not directmatch[0].direct and not not_aligned:   # don't reverse complement if not_aligned
        final_sequence = final_sequence.reverse_complement

    sample=None

    if tags[0] is not None:                                     # Direct  tag known
        if tags[1] is not None:                                # Reverse tag known
            sample = samples.get(tags, None)             
        else:                                                   # Reverse tag known
            s=[samples[x] for x in samples if x[0]==tags[0]]
            if len(s)==1:
                sample=s[0]
            elif len(s)>1:
                final_sequence[b'error']=b'multiple samples match tags'
                return False, final_sequence
            else:
                sample=None
    else: 
        if tags[1] is not None:                                 # Reverse tag known
            s=[samples[x] for x in samples if x[1]==tags[1]]
            if len(s)==1:
                sample=s[0]
            elif len(s)>1:
                final_sequence[b'error']=b'multiple samples match tags'
                return False, final_sequence
            else:                                               # Reverse tag known
                sample=None
    
    if sample is None:
        final_sequence[b'error']=b"Cannot assign sequence to a sample"
        return False, final_sequence
    
    final_sequence.update(sample)
    
    if not not_aligned:
        final_sequence[b'seq_length']=len(final_sequence)
        
    return True, final_sequence


def run(config):
        
    DMS.obi_atexit()
    
    logger("info", "obi ngsfilter")

    assert config['ngsfilter']['info_view'] is not None, "Option -t must be specified"

    # Open the input
    
    forward = None
    reverse = None
    input = None
    not_aligned = False
    
    input = open_uri(config['obi']['inputURI'])
    if input is None:
        raise Exception("Could not open input reads")
    if input[2] != View_NUC_SEQS:
        raise NotImplementedError('obi ngsfilter only works on NUC_SEQS views')

    if "reverse" in config["ngsfilter"]:
        
        forward = input[1]        
        
        rinput = open_uri(config["ngsfilter"]["reverse"])
        if rinput is None:
            raise Exception("Could not open reverse reads")
        if rinput[2] != View_NUC_SEQS:
            raise NotImplementedError('obi ngsfilter only works on NUC_SEQS views')
        
        reverse = rinput[1]
    
        if len(forward) != len(reverse):
            raise Exception("Error: the number of forward and reverse reads are different")
        
        entries = [forward, reverse]
        not_aligned = True

        input_dms_name = [forward.dms.name, reverse.dms.name]
        input_view_name = [forward.name, reverse.name]
    
    else:
        entries = input[1]
        input_dms_name = [entries.dms.name]
        input_view_name = [entries.name]

    
    if not_aligned:
        entries_len = len(forward)
    else:
        entries_len = len(entries)
    
    # Open the output
    output = open_uri(config['obi']['outputURI'],
                      input=False,
                      newviewtype=View_NUC_SEQS)
    
    if output is None:
        raise Exception("Could not create output view")
    
    o_view = output[1]
    
    # Open the view containing the informations about the tags and the primers
    info_input = open_uri(config['ngsfilter']['info_view'])
    if info_input is None:
        raise Exception("Could not read the view containing the informations about the tags and the primers")
    info_view = info_input[1]
    input_dms_name.append(info_input[0].name)   
    input_view_name.append(info_input[1].name)

    # Open the unidentified view
    if 'unidentified' in config['ngsfilter'] and config['ngsfilter']['unidentified'] is not None:  # TODO keyError if undefined problem
        unidentified_input = open_uri(config['ngsfilter']['unidentified'],
                                      input=False,
                                      newviewtype=View_NUC_SEQS)
        if unidentified_input is None:
            raise Exception("Could not open the view containing the unidentified reads")
        unidentified = unidentified_input[1]
    else:
        unidentified = None
        
    # Initialize the progress bar
    pb = ProgressBar(entries_len, config, seconde=5)

    # Check and store primers and tags
    infos = read_info_view(info_view, error=config['ngsfilter']['error'], verbose=False, not_aligned=not_aligned)   # TODO obi verbose option
    
    if not_aligned:
        Column.new_column(o_view, REVERSE_SEQ_COLUMN_NAME, OBI_SEQ)
        Column.new_column(o_view, REVERSE_QUALITY_COLUMN_NAME, OBI_QUAL, associated_column_name=REVERSE_SEQ_COLUMN_NAME, associated_column_version=o_view[REVERSE_SEQ_COLUMN_NAME].version)
        
        Column.new_column(unidentified, REVERSE_SEQ_COLUMN_NAME, OBI_SEQ)
        Column.new_column(unidentified, REVERSE_QUALITY_COLUMN_NAME, OBI_QUAL, associated_column_name=REVERSE_SEQ_COLUMN_NAME, associated_column_version=unidentified[REVERSE_SEQ_COLUMN_NAME].version)
    
    g = 0
    u = 0
    try:
        for i in range(entries_len):
            pb(i)
            if not_aligned:
                modseq = [Nuc_Seq.new_from_stored(forward[i]), Nuc_Seq.new_from_stored(reverse[i])]
            else:
                modseq = [Nuc_Seq.new_from_stored(entries[i])]
            good, oseq = annotate(modseq, infos)
            if good:
                o_view[g].set(oseq.id, oseq.seq, definition=oseq.definition, quality=oseq.quality, tags=oseq)
                g+=1
            elif unidentified is not None:
                unidentified[u].set(oseq.id, oseq.seq, definition=oseq.definition, quality=oseq.quality, tags=oseq)
                u+=1
    except Exception, e:
        raise RollbackException("obi ngsfilter error, rollbacking views: "+str(e), o_view, unidentified)
    
    # Save command config in View and DMS comments
    command_line = " ".join(sys.argv[1:])
    o_view.write_config(config, "ngsfilter", command_line, input_dms_name=input_dms_name, input_view_name=input_view_name)
    unidentified.write_config(config, "ngsfilter", command_line, input_dms_name=input_dms_name, input_view_name=input_view_name)
    # TODO add comment about unidentified seqs
    output[0].record_command_line(command_line)   # TODO if same dms...
    
    print("\n")
    print(repr(o_view))

    input[0].close()
    output[0].close()
    info_input[0].close()
    unidentified_input[0].close()



# TODO ??
#    if options.taglist is not None:
#TODO: Patch when no taglists
#    else:
#        options.direct=options.direct.lower()
#        options.reverse=options.reverse.lower()
#        primers={options.direct:(options.taglength,{})}
#        if options.reverse is not None:
#            reverse = options.reverse
#        else:
#            reverse = '-'
#        primers[options.direct][1][reverse]={'-':('-','-',True,None)}   

