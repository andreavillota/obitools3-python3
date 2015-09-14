#cython: language_level=3

from .capidmscolumn_bool cimport *


cdef class OBIDMS_column_bool(OBIDMS_column) :

    def get_item(self, line_nb, element_name):
        value = obi_column_get_obibool_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'))
        if obi_errno > 0 :
            raise IndexError(line_nb, element_name)
        return value
    

cdef class OBIDMS_column_bool_read(OBIDMS_column_bool) :     

    def set_item(self, line_nb, element_name, value):
        raise Exception('Column is read-only')
    
    def close(self):
        if obi_close_column(self.pointer) < 0 :
            raise Exception("Problem closing a column")
                        
        
cdef class OBIDMS_column_bool_writable(OBIDMS_column_bool) :     
  
    def set_item(self, line_nb, element_name, value):
        return obi_column_set_obibool_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'), value)

    def close(self):
        if obi_truncate_and_close_column(self.pointer) < 0 :
            raise Exception("Problem closing a column")
                        
    
    