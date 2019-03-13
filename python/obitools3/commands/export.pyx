#cython: language_level=3

from obitools3.apps.progress cimport ProgressBar  # @UnresolvedImport
from obitools3.uri.decode import open_uri
from obitools3.apps.config import logger
from obitools3.dms import DMS
from obitools3.dms.obiseq import Nuc_Seq

from obitools3.apps.optiongroups import addMinimalInputOption, \
                                        addExportOutputOption

import sys

__title__="Export a view to a different file format"


def addOptions(parser):
    
    addMinimalInputOption(parser)
    addExportOutputOption(parser)


def run(config):
        
    DMS.obi_atexit()
    
    logger("info", "obi export : exports a view to a different file format")
    
    # Open the input
    input = open_uri(config['obi']['inputURI'])
    if input is None:
        raise Exception("Could not read input")
    iview = input[1]
            
    # Open the output
    output = open_uri(config['obi']['outputURI'],
                      input=False)
    if output is None:
        raise Exception("Could not open output URI")

    output_object = output[0]
    writer = output[1]
        
     # Check that the input view has the type NUC_SEQS if needed    # TODO discuss, maybe bool property
    if (output[2] == Nuc_Seq) and (iview.type != b"NUC_SEQS_VIEW") :  # Nuc_Seq_Stored? TODO
        raise Exception("Error: the view to export in fasta or fastq format is not a NUC_SEQS view")
   
    # Initialize the progress bar
    pb = ProgressBar(len(iview), config, seconde=5)
    
    i=0
    for seq in iview :
        pb(i)
        try:
            writer(seq)
        except StopIteration:
            break
        i+=1

    pb(i, force=True)
    print("", file=sys.stderr)

    # TODO save command in input dms?
    
    output_object.close()
    iview.close()
    input[0].close()

    logger("info", "Done.")
