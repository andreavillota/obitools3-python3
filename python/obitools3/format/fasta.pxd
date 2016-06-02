from .header cimport HeaderFormat
from cython.view cimport array as cvarray

cdef class FastaFormat:

    cdef HeaderFormat headerFormater
    
    cdef size_t  sequenceBufferLength
    cdef cvarray sequenceBuffer
