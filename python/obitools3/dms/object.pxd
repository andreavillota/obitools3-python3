#cython: language_level=3


cdef dict __c_cython_mapping__


cdef class OBIObject:

    cdef dict _dependent_object
   
    cdef register(self, OBIObject object)
    cdef unregister(self, OBIObject object)
    cpdef close(self)


cdef class OBIWrapper(OBIObject):
    
    cdef void*  _pointer
    cdef size_t cid(self)
        
    cpdef bint active(self)
    
    @staticmethod
    cdef object new_wrapper(type constructor, void* pointer)


cdef class OBIObjectClosedInstance(Exception):
    pass
