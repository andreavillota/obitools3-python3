#cython: language_level=3

from .capidmscolumn cimport *


cdef class OBIDMS_column:
    
    def __init__(self, dms_name, column_name, type, nb_elements):
        self.dms = obi_dms(dms_name)
        self.pointer = obi_create_column(self.dms, column_name, type, nb_elements)
