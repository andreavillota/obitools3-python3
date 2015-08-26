#cython: language_level=3

from .capidmscolumn_idx cimport *


cdef class OBIDMS_column_idx(OBIDMS_column) :
  
    def set_item(self, line_nb, element_name, value):
        return obi_column_set_idx_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'), value)
     
    def get_item(self, line_nb, element_name):
        return obi_column_get_idx_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'))
    