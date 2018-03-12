#cython: language_level=3

'''
Created on 30 mars 2016

@author: coissac
'''

from obitools3.dms.obiseq cimport Nuc_Seq


def fastqIterator(lineiterator, 
                  int skip=0,
                  only=None,
                  int offset=-1,
                  bint noquality=False,
                  firstline=None,
                  int buffersize=100000000
                 ):
    if noquality:
        return fastqWithoutQualityIterator(lineiterator,
                                           skip,only,
                                           firstline,
                                           buffersize)
    else:
        return fastqWithQualityIterator(lineiterator,
                                        skip,only,
                                        offset,
                                        firstline,
                                        buffersize)
    
def fastqWithQualityIterator(lineiterator, 
                  int skip=0,
                  only=None,
                  int offset=-1,
                  firstline=None,
                  int buffersize=100000000
                 ):
    cdef LineBuffer lb
    cdef str        ident
    cdef str        definition
    cdef dict       tags
    cdef bytes      sequence
    cdef bytes      quality
    cdef int        skipped, lines_to_skip, ionly, read
    cdef int        j
    
    if only is None:
        ionly=-1
    else:
        ionly=int(only)

    if isinstance(lineiterator, (str, bytes)):
        lineiterator=uopen(lineiterator)        
    if isinstance(lineiterator, LineBuffer):
        iterator = iter(lineiterator)
    else:
        if hasattr(lineiterator, "readlines"):
            iterator = iter(LineBuffer(lineiterator, buffersize))
        elif hasattr(lineiterator, '__next__'):
            iterator = lineiterator
        else:
            raise Exception("Invalid line iterator")

    i = iterator
    lines_to_skip = skip*4 - (firstline is not None)
    
    for skipped in range(lines_to_skip):
        next(i)
    
    if skip > 0:
        firstline=None
    
    read=0
    
    if firstline is None:
        hline = next(i)
    else:
        hline = firstline
        
    for line in i:
        
        if ionly >= 0 and read >= ionly:
            break
        
        ident,tags,definition = parseHeader(hline)
        sequence  = str2bytes(line[0:-1])
        next(i)
        quality   = str2bytes(next(i)[0:-1])

        seq = Nuc_Seq(ident,
                      sequence,
                      definition=definition,
                      quality=quality,
                      offset=offset,
                      tags=tags)
        
        yield seq

#         yield { "id"         : ident,
#                 "definition" : definition,
#                 "sequence"   : sequence,
#                 "quality"    : quality,
#                 "offset"     : offset,
#                 "tags"       : tags,
#                 "annotation" : {}
#               }
    
        read+=1
        hline = next(i)
    

def fastqWithoutQualityIterator(lineiterator, 
                  int skip=0,
                  only=None,
                  firstline=None,
                  int buffersize=100000000
                 ):
    cdef str        ident
    cdef str        definition
    cdef dict       tags
    cdef bytes      sequence
    cdef bytes      quality
    cdef int        skipped, lines_to_skip, ionly, read
    cdef int        j
    
    if only is None:
        ionly=-1
    else:
        ionly=int(only)
    
    if isinstance(lineiterator, (str, bytes)):
        lineiterator=uopen(lineiterator)        
    if isinstance(lineiterator, LineBuffer):
        iterator = iter(lineiterator)
    else:
        if hasattr(lineiterator, "readlines"):
            iterator = iter(LineBuffer(lineiterator, buffersize))
        elif hasattr(lineiterator, '__next__'):
            iterator = lineiterator
        else:
            raise Exception("Invalid line iterator")
    
    i = iterator
    lines_to_skip = skip*4 - (firstline is not None)
    
    for skipped in range(lines_to_skip):
        next(i)
     
    if skip > 0:
        firstline=None
    
    read=0
    
    if firstline is None:
        hline = next(i)
    else:
        hline = firstline
    
    for line in i:
                
        if ionly >= 0 and read >= ionly:
            break
       
        ident,tags,definition = parseHeader(hline)
        sequence  = str2bytes(line[0:-1])
        next(i)
        next(i)
                
        seq = Nuc_Seq(ident,
                      sequence,
                      definition=definition,
                      quality=None,
                      offset=-1,
                      tags=tags)
        
        yield seq

#         yield { "id"         : ident,
#                 "definition" : definition,
#                 "sequence"   : sequence,
#                 "quality"    : None,
#                 "offset"     : None,
#                 "tags"       : tags,
#                 "annotation" : {}
#               }
    
        read+=1
        hline = next(i)
        
