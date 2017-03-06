#cython: language_level=3

from .capi.obidms       cimport OBIDMS_p
from .capi.obitypes     cimport obiversion_t, \
                                obitype_t, \
                                index_t
                                
from .object cimport OBIWrapper


cdef dict __OBIDMS_COLUMN_CLASS__
cdef dict __OBIDMS_VIEW_CLASS__


cdef class DMS(OBIWrapper):
        
    @staticmethod
    cdef type get_python_type(obitype_t obitype)

    @staticmethod
    cdef DMS new(object dms_name)

    cpdef close(self)
    cpdef int view_count(self)
    cpdef bint is_view_writable(self, object view_name)
