#cython: language_level=3

from .capi.obidms       cimport OBIDMS_p
from .capi.obitypes     cimport obiversion_t, \
                                obitype_t, \
                                index_t
                                
from .object cimport OBIObject

cdef dict __OBIDMS_COLUMN_CLASS__
cdef dict __OBIDMS_VIEW_CLASS__
        
cdef class DMS(OBIObject):

    cdef OBIDMS_p _pointer
    
    @staticmethod
    cdef type get_column_class(obitype_t obitype)
    
    @staticmethod
    cdef type get_python_type(obitype_t obitype)

    cpdef close(self)
    cpdef int view_count(self)

#    cpdef dict read_views(self)    TODO

