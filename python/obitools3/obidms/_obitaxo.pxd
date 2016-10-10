#cython: language_level=3

from .capi.obitaxonomy cimport ecotx_t, OBIDMS_taxonomy_p


cdef class OBI_Taxonomy :

    cdef str               _name
    cdef OBIDMS_taxonomy_p _pointer
    
    cpdef close(self)

 
cdef class OBI_Taxon :

    cdef ecotx_t* _pointer
