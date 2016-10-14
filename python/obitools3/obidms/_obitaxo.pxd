#cython: language_level=3

from .capi.obitaxonomy cimport ecotx_t, OBIDMS_taxonomy_p
from ._obidms cimport OBIDMS


cdef class OBI_Taxonomy :

    cdef str               _name
    cdef OBIDMS_taxonomy_p _pointer
    cdef OBIDMS            _dms
    
    cpdef close(self)
    cpdef _write(self, str prefix)

 
cdef class OBI_Taxon :

    cdef ecotx_t* _pointer
