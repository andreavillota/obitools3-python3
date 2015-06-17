#cython: language_level=3

from .capidms cimport *

cdef class OBIDMS:
    
    def __init__(self, dms_name):
        self.pointer = obi_dms(dms_name)
        
    def __del__(self):
        obi_close_dms(self.pointer)
