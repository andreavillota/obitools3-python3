#cython: language_level=3

from .capidmscolumn_char cimport *


cdef class OBIDMS_column_char(OBIDMS_column) :
  
    def set_item(self, line_nb, element_name, value):
        return obi_column_set_char_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'), value.encode('utf-8'))
     
    def get_item(self, line_nb, element_name):
        return (obi_column_get_char_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'))).decode(encoding='utf-8')[:1]
        
    