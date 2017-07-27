#cython: language_level=3

from .view.view cimport Line


cdef class Seq(dict) :
    cdef dict _annotations

    
cdef class Nuc_Seq(Seq) :

    cdef object _quality   
    #cpdef object reverse_complement(self)    
    

cdef class Seq_Stored(Line) :
    pass


cdef class Nuc_Seq_Stored(Seq_Stored) :

    cpdef set_quality_int(self, list new_qual)
    cpdef set_quality_char(self, bytes new_qual, int offset=*)
    #cpdef object reverse_complement(self)