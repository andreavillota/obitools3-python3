#cython: language_level=3

'''
Created on 30 mars 2016

@author: coissac
'''

def fastqIterator(lineiterator, 
                  int buffersize=100000000,
                  int skip=0):
    cdef LineBuffer lb
    cdef str        ident
    cdef str        definition
    cdef dict       tags
    cdef bytes      sequence
    cdef bytes      quality
    cdef int        skipped, lines_to_skip
    cdef int        j
    
    if isinstance(lineiterator,(str,bytes)):
        lineiterator=uopen(lineiterator)
    
    if isinstance(lineiterator, LineBuffer):
        lb=lineiterator
    else:
        lb=LineBuffer(lineiterator,buffersize)
    
    lines_to_skip = skip*4
    skipped = 0
    i = iter(lb)
    
    for line in i:
        
        if skipped < lines_to_skip :
            skipped += 1
            pass
        
        else :
            ident,tags,definition = parseHeader(line)
            sequence  = str2bytes(next(i)[0:-1])
            next(i)
            quality   = str2bytes(next(i)[0:-1])
    
            yield { "id"         : ident,
                    "definition" : definition,
                    "sequence"   : sequence,
                    "quality"    : quality,
                    "tags"       : tags,
                    "annotation" : {}
                  }
        
        
