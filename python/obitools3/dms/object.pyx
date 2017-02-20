#cython: language_level=3

cdef class OBIObject:
    
    cpdef register(self, OBIObject object):
        self._dependent_object[id(object)]=object

        
    cpdef unregister(self, OBIObject object):
        del self._dependent_object[id(object)]


    def close(self):
        cdef OBIObject object
        cdef list toclose = list(self._dependent_object.values())
        
        for object in toclose:
            object.close()
            
        assert len(dependent_object.values)==0
    
            
    def __init__(self):
        self._dependent_object={}
    
    
    def __dealloc__(self):
        """
        Destructor of any OBI instance.
        
        The destructor automatically calls the `close` method and
        therefore frees all the associated memory.
        """
        
        self.close()

    
cdef class OBIObjectClosedInstance(Exception):
    pass
