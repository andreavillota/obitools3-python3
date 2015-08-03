#cython: language_level=3

from .capidms cimport *

cdef class OBIDMS :
    
    def __init__(self, dms_name) :
        dms_name_b = dms_name.encode(encoding='UTF-8')
        self.pointer = obi_dms(dms_name_b)
        
#    def __del__(self) :
#        obi_close_dms(self.pointer)

    def list(self):
        obi_list_columns(self.pointer)