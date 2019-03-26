#cython: language_level=3
                                
from obitools3.dms.object cimport OBIWrapper

from obitools3.dms.capi.obidms cimport OBIDMS_p


cdef class DMS(OBIWrapper):

    cdef inline OBIDMS_p pointer(self)
    cpdef int view_count(self)


cdef class DMS_comments(dict):
    cdef DMS _dms
