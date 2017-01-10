#cython: language_level=3

cdef class OBIObject:
    
    cpdef register(self, OBIObject object):
        self._dependent_object[id(object)]=object
        
    cpdef close(self):
        cdef OBIObject object
        
        for object in self._dependent_object.values():
            object.close()
            
    def __init__(self):
        self._dependent_object={}
            
    def __dealloc__(self):
        """
        Destructor of the DMS instance.
        
        The destructor automatically call the `close` method and
        therefore free all the associated memory.
        """
        
        self.close()
        
cdef class OBIObjectClosedInstance(Exception):
    pass
