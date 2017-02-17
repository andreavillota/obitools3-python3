#cython: language_level=3

from ._obiview cimport OBIView_line


cdef class OBI_Seq(dict) :
    cdef str    _id
    cdef object _seq
    cdef str    _definition


cdef class OBI_Nuc_Seq(OBI_Seq) :
    cdef object _quality   
    cpdef object get_str_quality(self)
    
    #cpdef object reverse_complement(self)    

cdef class OBI_Nuc_Seq_Stored(OBIView_line) :
    cpdef object get_str_quality(self)
    
    #cpdef object reverse_complement(self)
