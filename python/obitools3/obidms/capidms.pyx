#cython: language_level=3

from .capidms cimport *

cdef class OBIDMS:
    
    def __init__(self,name):
        self.pointer = obi_dms(name)
        
    def __del__(self):
        obi_close_dms(self.pointer)