#from .capidms cimport *

cdef extern from *:
    ctypedef char* const_char_p "const char*"

cdef extern from "obidms.h":
    struct OBIDMS_t:
        pass

    ctypedef OBIDMS_t* OBIDMS_p 

    OBIDMS_p obi_create_dms(const_char_p name)
    
    OBIDMS_p obi_open_dms(const_char_p name)
    
    int obi_close_dms(OBIDMS_p dms)


cdef class OBIDMS:
    
    cdef OBIDMS_p pointer

    def __init__(self,name):
        self.pointer = obi_create_dms(name)
        
    def __del__(self):
        obi_close_dms(self.pointer)