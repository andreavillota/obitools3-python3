#cython: language_level=3

from .view.view cimport Line


cdef class Seq(dict) :
    cdef dict _annotations

    
cdef class Nuc_Seq(Seq) :
    
    cdef char*  _reverse_complement
    cdef object _quality_array
    cpdef bytes build_reverse_complement(self)    
    

cdef class Seq_Stored(Line) :
    pass


cdef class Nuc_Seq_Stored(Seq_Stored) :
    
    cdef  char* _reverse_complement
    cpdef set_quality_int(self, list new_qual)
    cpdef set_quality_char(self, bytes new_qual, int offset=*)
    cpdef bytes build_reverse_complement(self)