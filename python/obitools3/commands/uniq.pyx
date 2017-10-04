#cython: language_level=3

from obitools3.apps.progress cimport ProgressBar  # @UnresolvedImport
from obitools3.dms.dms cimport DMS
from obitools3.dms.view.view cimport View, Line
from obitools3.dms.view.typed_view.view_NUC_SEQS cimport View_NUC_SEQS
from obitools3.dms.column.column cimport Column, Column_line
from obitools3.dms.capi.obiview cimport QUALITY_COLUMN, COUNT_COLUMN, NUC_SEQUENCE_COLUMN, ID_COLUMN
from obitools3.dms.capi.obitypes cimport OBI_INT, OBI_STR, index_t
from obitools3.apps.optiongroups import addSequenceInputOption, addMinimalOutputOption, addTaxonomyInputOption
from obitools3.uri.decode import open_uri
from obitools3.apps.config import logger


__title__="Groups records together"
 

 
def addOptions(parser):
 
    addSequenceInputOption(parser)
    addMinimalOutputOption(parser)
    addTaxonomyInputOption(parser)
 
    group = parser.add_argument_group('obi uniq specific options')
 
    group.add_argument('--merge', '-m',
                       action="append", dest="uniq:merge",
                       metavar="<TAG NAME>",
                       default=[],
                       type=str,
                       help="Attributes to merge.")     # TODO must be a 1 elt/line column

    group.add_argument('--merge-ids', '-e',
                       action="store_true", dest="uniq:mergeids",
                       default=False,
                       help="ONLY WORKING ON SMALL SETS FOR NOW Add the merged key with all ids of merged sequences.")
   
    group.add_argument('--category-attribute', '-c',
                        action="append", dest="uniq:categories",
                        metavar="<Attribute Name>",
                        default=[],
                        help="Add one attribute to the list of attributes "
                             "used to group sequences before dereplication "
                             "(option can be used several times).")

#     group.add_argument('--prefix', '-p',
#                         action="store_true", dest="uniq:prefix",
#                         default=False,
#                         help="Dereplication is done based on prefix matching: "
#                              "(i) The shortest sequence of each group is a prefix "
#                              "of any sequence of its group (ii) Two shortest "
#                              "sequences of any couple of groups are not the"
#                              "prefix of the other one.")


cdef merge_taxonomy_classification(View_NUC_SEQS o_view, Taxonomy taxonomy) :
    
    cdef int    taxid
    cdef Line   seq
    cdef list   m_taxids
    cdef bytes  k
    cdef object tsp
    cdef object tgn
    cdef object tfa
    cdef object sp_sn
    cdef object gn_sn
    cdef object fa_sn

    # Create columns
    if 'species' in o_view and o_view['species'].data_type_int != OBI_INT :
        o_view.delete_column('species')
    if 'species' not in o_view:
        Column.new_column(o_view, 
                          'species', 
                          OBI_INT
                         )

    if 'genus' in o_view and o_view['genus'].data_type_int != OBI_INT :
        o_view.delete_column('genus')
    if 'genus' not in o_view:
        Column.new_column(o_view, 
                          'genus', 
                          OBI_INT
                         )

    if 'family' in o_view and o_view['family'].data_type_int != OBI_INT :
        o_view.delete_column('family')
    if 'family' not in o_view:
        Column.new_column(o_view, 
                          'family', 
                          OBI_INT
                         )

    if 'species_name' in o_view and o_view['species_name'].data_type_int != OBI_STR :
        o_view.delete_column('species_name')
    if 'species_name' not in o_view:
        Column.new_column(o_view, 
                          'species_name', 
                          OBI_STR
                         )

    if 'genus_name' in o_view and o_view['genus_name'].data_type_int != OBI_STR :
        o_view.delete_column('genus_name')
    if 'genus_name' not in o_view:
        Column.new_column(o_view, 
                          'genus_name', 
                          OBI_STR
                         )

    if 'family_name' in o_view and o_view['family_name'].data_type_int != OBI_STR :
        o_view.delete_column('family_name')
    if 'family_name' not in o_view:
        Column.new_column(o_view, 
                          'family_name', 
                          OBI_STR
                         )

    if 'rank' in o_view and o_view['rank'].data_type_int != OBI_STR :
        o_view.delete_column('rank')
    if 'rank' not in o_view:
        Column.new_column(o_view, 
                          'rank', 
                          OBI_STR
                         )

    if 'scientific_name' in o_view and o_view['scientific_name'].data_type_int != OBI_STR :
        o_view.delete_column('scientific_name')
    if 'scientific_name' not in o_view:
        Column.new_column(o_view, 
                          'scientific_name', 
                          OBI_STR
                         )

    for seq in o_view:
        
        if 'merged_taxid' in seq :
            m_taxids = []
            for k in seq['merged_taxid'].keys() :
                if seq['merged_taxid'][k] is not None:
                    m_taxids.append(int(k))
            taxid = taxonomy.last_common_taxon(*m_taxids)
            seq['taxid'] = taxid
            tsp = taxonomy.get_species(taxid)
            tgn = taxonomy.get_genus(taxid)
            tfa = taxonomy.get_family(taxid)
            
            if tsp is not None:
                sp_sn = taxonomy.get_scientific_name(tsp)
            else:
                sp_sn = None   # TODO was '###', discuss
                tsp = None     # TODO was '-1', discuss
                
            if tgn is not None:
                gn_sn = taxonomy.get_scientific_name(tgn)
            else:
                gn_sn = None
                tgn = None
                
            if tfa is not None:
                fa_sn = taxonomy.get_scientific_name(tfa)
            else:
                fa_sn = None
                tfa = None
                
            seq['species'] = tsp
            seq['genus'] = tgn
            seq['family'] = tfa
                
            seq['species_name'] = sp_sn
            seq['genus_name'] = gn_sn
            seq['family_name'] = fa_sn
            
            seq['rank'] = taxonomy.get_rank(taxid)
            seq['scientific_name'] = taxonomy.get_scientific_name(taxid)


cdef uniq_sequences(View_NUC_SEQS view, View_NUC_SEQS o_view, ProgressBar pb, list mergedKeys_list=None, Taxonomy taxonomy=None, bint mergeIds=False, list categories=None) :
     
    cdef int            i
    cdef int            o_idx
    cdef int            u_idx
    cdef tuple          u_id
    cdef int            i_count
    cdef set            mergedKeys
    cdef dict           uniques
    cdef dict           merged_infos
    cdef object         iter_view
    cdef Line           i_seq
    cdef Line           o_seq
    cdef str            key
    cdef bytes          key_b
    cdef str            mkey
    cdef str            merged_col_name
    cdef Column         i_col
    cdef Column         seq_col
    cdef object         to_merge
    cdef Column_line    mcol
    cdef Column_line    i_mcol  
    cdef list           catl
    cdef dict           merged_ids_dict
    cdef int            nb_ids_max
    cdef set            ids_list    
    cdef bytes          k
    cdef int            n
    cdef dict           taxid_dist_dict

    #print(categories)
    
    uniques = {}
        
    if mergedKeys_list is not None:
        mergedKeys=set(mergedKeys_list)
    else:
        mergedKeys=set() 
    
    if taxonomy is not None:
        mergedKeys.add('taxid')
        
    if categories is None:
        categories = []
        
    # Going through columns to merge a first time to create merged columns with the good number of elements per line and elemnts names
    logger("info", "First browsing through the input")
    merged_infos = {}
    i = 0
    iter_view = iter(view)
    for i_seq in iter_view:
        pb(i)
        for key in mergedKeys:
            mkey = "merged_%s" % key 
            if key in i_seq:    # TODO what if mkey already in i_seq?
                if mkey not in merged_infos:
                    merged_infos[mkey] = {}
                    mkey_infos = merged_infos[mkey]
                    mkey_infos['nb_elts'] = 1
                    mkey_infos['elt_names'] = [i_seq[key]]
                else:
                    mkey_infos = merged_infos[mkey]
                    if i_seq[key] not in mkey_infos['elt_names']:     # TODO make faster? but how?
                        mkey_infos['elt_names'].append(i_seq[key])
                        mkey_infos['nb_elts'] += 1
        i+=1

    for key in mergedKeys:
        merged_col_name = "merged_%s" % key
        i_col = view[key]
        Column.new_column(o_view, 
                          merged_col_name, 
                          OBI_INT, 
                          nb_elements_per_line=merged_infos[merged_col_name]['nb_elts'],
                          elements_names=merged_infos[merged_col_name]['elt_names'],
                          comments=i_col.comments,
                          alias=merged_col_name     # TODO what if it already exists
                         )
         
    del(merged_infos)
    
    logger("info", "Second browsing through the input")
    merged_ids_dict = {}
    taxid_dist_dict = {}
    i = 0
    o_idx = 0
    seq_col = view[NUC_SEQUENCE_COLUMN]
    
    iter_view = iter(view)
    for i_seq in iter_view :
        pb(i)
        
        # This can't be done in the same line as the u_id tuple creation because it generates a bug
        # where Cython (version 0.25.2) does not detect the reference to the categs_list variable and deallocates 
        # it at the beginning of the function.
        # (Only happens if categs_list is an optional parameter, which it is).
        catl = []
        for x in categories :
            catl.append(i_seq[x])    
        
        u_id = tuple(catl) + (seq_col.get_line_idx(i),)
        #u_id = tuple(i_seq[x] for x in categories) + (seq_col.get_line_idx(i),)  # The line that cython can't read properly
        
        if u_id in uniques:
            
            if COUNT_COLUMN not in i_seq or i_seq[COUNT_COLUMN] is None:
                i_count = 1
            else:
                i_count = i_seq[COUNT_COLUMN]

            u_idx = uniques[u_id]
            o_seq = o_view[u_idx]                    
            o_seq[COUNT_COLUMN] += i_count
                        
            for key in mergedKeys:
                if key=='taxid' and mergeIds:
                    if 'taxid_dist' in i_seq:
                        taxid_dist_dict[o_seq.id].update(i_seq["taxid_dist"])
                    if 'taxid' in i_seq:
                        taxid_dist_dict[o_seq.id][i_seq.id] = i_seq['taxid']
                
                mkey = "merged_%s" % key
                #cas ou on met a jour les merged_keys mais il n'y a pas de merged_keys dans la sequence qui arrive
                if key in i_seq:
                    to_merge = str(i_seq[key])
                    mcol = o_seq[mkey]
                    if mcol[to_merge] is None:
                        mcol[to_merge] = i_count
                    else:
                        mcol[to_merge] = mcol[to_merge] + i_count
                #cas ou merged_keys existe deja
                else:   # TODO is this a good else
                    if mkey in i_seq:
                        mcol = o_seq[mkey]
                        i_mcol = i_seq[mkey]
                        for key_b in i_mcol:
                            if mcol[key_b] is None:
                                mcol[key_b] = i_mcol[key_b]
                            else:
                                mcol[key_b] = mcol[key_b] + i_mcol[key_b]

            for key_b in i_seq.keys():
                # Merger proprement l'attribut merged s'il existe
                # TODO make special columns list?
                if key_b != COUNT_COLUMN and key_b != ID_COLUMN and key_b != NUC_SEQUENCE_COLUMN and key_b in o_seq and o_seq[key_b] != i_seq[key_b] :
                    o_seq[key_b] = None
                                        
            if mergeIds :
                merged_ids_dict[o_seq.id].append(i_seq.id)
                #o_seq['merged'].append(i_seq.id)
            
        else:
            o_view[o_idx] = i_seq
            o_seq = o_view[o_idx]
            uniques[u_id] = o_idx
            o_idx += 1

            if COUNT_COLUMN not in o_seq or o_seq[COUNT_COLUMN] is None:
                o_seq[COUNT_COLUMN] = 1
            
            for key in mergedKeys:
                if key=='taxid' and mergeIds:
                    if 'taxid' in o_seq and 'taxid_dist' not in o_seq:
                        taxid_dist_dict[i_seq.id] = {}
                    if 'taxid' in o_seq:
                        taxid_dist_dict[i_seq.id][o_seq.id] = o_seq['taxid']
                mkey = "merged_%s" % key
                if key in o_seq:
                    to_merge = str(o_seq[key])
                    mcol = o_seq[mkey]
                    if to_merge in mcol and mcol[to_merge] is not None:
                        mcol[to_merge] = mcol[to_merge] + o_seq[COUNT_COLUMN]
                    else:
                        mcol[to_merge] = o_seq[COUNT_COLUMN]
                    o_seq[key] = None   # TODO delete column eventually -> make C function that deletes 'empty' columns
                        
            if mergeIds:
                merged_ids_dict[o_seq.id] = [o_seq.id]
                #o_seq['merged']=[o_seq.id]
            
        i+=1 
    
    # Merged ids column
    if mergeIds :
        logger("info", "Building merged ids column")
        nb_ids_max = 0
        ids_list = set()
        for k in merged_ids_dict :
            ids_list = set(list(ids_list) + merged_ids_dict[k])
            n = len(merged_ids_dict[k])
            if n > nb_ids_max :
                nb_ids_max = n
                
        Column.new_column(o_view,
                          "merged",
                          OBI_STR,
                          nb_elements_per_line=nb_ids_max,
                          elements_names=None,
                          comments="obi uniq merged ids",
                          alias="merged"     # TODO what if it already exists
                         )
        
        for o_seq in o_view:
            o_seq['merged'] = merged_ids_dict[o_seq.id]

    if mergeIds and 'taxid' in mergedKeys:
        logger("info", "Building taxid dist column")
        Column.new_column(o_view, 
                          "taxid_dist", 
                          OBI_INT, 
                          nb_elements_per_line=len(ids_list),
                          elements_names=list(ids_list),
                          comments="obi uniq taxid dist",
                          alias="taxid_dist"     # TODO what if it already exists
                         )
                
        for o_seq in o_view:
            if o_seq.id in taxid_dist_dict :
                o_seq['taxid_dist'] = taxid_dist_dict[o_seq.id]

    if taxonomy is not None:
        logger("info", "Merging taxonomy classification")
        merge_taxonomy_classification(o_view, taxonomy)


     
def run(config):
    
    cdef tuple         input
    cdef tuple         output 
    cdef tuple         taxo_uri
    cdef Taxonomy      taxo
    cdef View_NUC_SEQS entries
    cdef View_NUC_SEQS o_view
    cdef ProgressBar   pb
     
    logger("info","obi uniq")
    
    input = open_uri(config['obi']['inputURI'])
    
    if input[2] != View_NUC_SEQS:
        raise NotImplementedError('obi uniq only works on NUC_SEQS views')
        
    output = open_uri(config['obi']['outputURI'],
                      input=False,
                      newviewtype=View_NUC_SEQS)
    
    # TODO exceptions not handled like they should be
    
    entries = input[1]
    o_view = output[1]
    if 'taxoURI' in config['obi'] :   # TODO default None problem
        taxo_uri = open_uri(config['obi']['taxoURI'])
        taxo = taxo_uri[1]
    else :
        taxo = None

    # Initialize the progress bar
    pb = ProgressBar(len(entries), config, seconde=5)

# TODO
#    if options.prefix:
#        usm = uniqPrefixSequence
#    else:
    usm = uniq_sequences
        
    usm(entries, o_view, pb, mergedKeys_list=config['uniq']['merge'], taxonomy=taxo, mergeIds=config['uniq']['mergeids'], categories=config['uniq']['categories'])       

    print("\n")
    print(repr(o_view))

    input[0].close()
    output[0].close()

