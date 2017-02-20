#cython: language_level=3

cdef class OBIObject:

    cdef dict _dependent_object
    
    cpdef register(self, OBIObject object)
    cpdef unregister(self, OBIObject object)
    cpdef close(self)

    
cdef class OBIObjectClosedInstance(Exception):
    pass
