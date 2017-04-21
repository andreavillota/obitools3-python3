#cython: language_level=3

from .view.view cimport Line


cdef class Seq(dict) :

    cdef str    _id
    cdef object _seq
    cdef str    _definition
    
    
cdef class Nuc_Seq(Seq) :

    cdef object _quality   
    #cpdef object reverse_complement(self)    
    
    
cdef class Nuc_Seq_Stored(Line) :

    cpdef object get_str_quality(self)
    #cpdef object reverse_complement(self)