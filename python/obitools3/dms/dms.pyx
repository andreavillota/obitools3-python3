#cython: language_level=3

from libc.stdlib  cimport free
from cpython.list cimport PyList_Size

from .capi.obidms cimport obi_dms, \
                          obi_close_dms, \
                          obi_dms_get_full_path
                                              
from .capi.obitypes cimport const_char_p
          
from obitools3.utils cimport bytes2str, \
                             str2bytes, \
                             tobytes, \
                             tostr
                             
from .object cimport OBIObjectClosedInstance

from pathlib import Path

                     
__OBIDMS_COLUMN_CLASS__ = {}


cdef class DMS(OBIWrapper):    
    
    @staticmethod
    cdef type get_python_type(obitype_t obitype):
        """
        Internal function returning the python type representing 
        an instance for a given obitype.
        """
        return __OBIDMS_COLUMN_CLASS__[obitype][1]
    
    
#     def __init__(self, size_t pointer) :
#         '''
#         Constructor of a obitools3.dms.DMS instance.
#         
#             @param dms_name: The name of the DMS
#             @type  dms_name: a `str` or a `bytes` instance   
#         '''
#         
#         print("hmmmm")
    
    
    @staticmethod
    cdef DMS new(object dms_name) :
        cdef OBIDMS_p pointer
        cdef DMS dms
        cdef bytes dms_name_b = tobytes(dms_name)
        pointer = obi_dms(<const_char_p> dms_name_b)      
        if pointer == NULL :
            raise Exception("Failed opening or creating an OBIDMS")
        dms = OBIWrapper.new_wrapper(DMS, pointer)
        return dms
    
    
    # name property getter
    @property
    def name(self):
        """
        Returns the name of the DMS instance
        
            @rtype: bytes
        """
        cdef OBIDMS_p pointer = <OBIDMS_p>(self._pointer)
        return <bytes> pointer.dms_name
        
    
    def close(self) :
        """
        Closes the DMS instance and free the associated memory
        
        The `close` method is automatically called by the object destructor.
        """
        cdef OBIDMS_p pointer = <OBIDMS_p>(self._pointer)
        
        if pointer!=NULL:
            OBIWrapper.close(self)
            if (obi_close_dms(pointer)) < 0 :
                raise Exception("Problem closing an OBIDMS")
            self._pointer=NULL
        else:
            raise OBIObjectClosedInstance()
      
        
    def keys(self):
        
        cdef OBIDMS_p pointer = <OBIDMS_p>(self._pointer)

        cdef const_char_p path = obi_dms_get_full_path(pointer,
                                                       b"VIEWS"
                                                       )
        
        if path==NULL:
            raise RuntimeError("Cannot retreive the Dataabase path")
        
        p = Path(bytes2str(path))
        
        free(path)
        
        for v in p.glob("*.obiview"):
            yield str2bytes(v.stem)
     
            
    def values(self):
        cdef bytes view_name
        
        for view_name in self.keys():
            yield self.get_view(view_name)
    
                
    def items(self):
        cdef bytes view_name
        
        for view_name in self.keys():
            yield (view_name,self.get_view(view_name))
    
    
    def __contains__(self, key):
        
        cdef OBIDMS_p pointer = <OBIDMS_p>(self._pointer)

        cdef str key_s = tostr(key)
        
        cdef const_char_p path = obi_dms_get_full_path(pointer,
                                                       b"VIEWS"
                                                       )
        p = Path(bytes2str(path),key_s)

        free(path)
        
        return p.with_suffix(".obiview").is_file()
    
    
    cpdef int view_count(self):
        return PyList_Size(list(self.keys()))
    
    
    def get_view(self):
        raise NotImplemented
    
    
    def __len__(self):
        return self.view_count()
    
    
    def __getitem__(self, object view_name):
        return self.get_view(view_name)
    
    
    def __iter__(self):
        return self.keys()
    
    
    cpdef bint is_view_writable(self, object view_name):
        raise NotImplemented
    
        