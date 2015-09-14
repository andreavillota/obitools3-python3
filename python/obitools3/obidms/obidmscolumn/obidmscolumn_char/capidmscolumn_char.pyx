#cython: language_level=3

from .capidmscolumn_char cimport *


cdef class OBIDMS_column_char(OBIDMS_column) :

    def get_item(self, line_nb, element_name):
        value = (obi_column_get_obichar_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'))).decode(encoding='utf-8')[:1]
        if obi_errno > 0 :
            raise IndexError(line_nb, element_name)
        return value


cdef class OBIDMS_column_char_read(OBIDMS_column_char) :     

    def set_item(self, line_nb, element_name, value):
        raise Exception('Column is read-only')

    def close(self):
        if obi_close_column(self.pointer) < 0 :
            raise Exception("Problem closing a column")
                        
        
cdef class OBIDMS_column_char_writable(OBIDMS_column_char) :     

    def set_item(self, line_nb, element_name, value):
        return obi_column_set_obichar_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'), value.encode('utf-8'))

    def close(self):
        if obi_truncate_and_close_column(self.pointer) < 0 :
            raise Exception("Problem closing a column")
     
        
    