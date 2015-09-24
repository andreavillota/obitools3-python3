#cython: language_level=3

from obitools3.obidms.obidmscolumn.capidmscolumn cimport obi_close_column
from obitools3.obidms.obidmscolumn.capidmscolumn cimport obi_truncate_and_close_column
from obitools3.obidms.capidms cimport obi_errno

from cpython.int cimport PyInt_FromLong

cdef class OBIDMS_column_int(OBIDMS_column) :

    def object get_item(self, size_t line_nb, str element_name):
        cdef obiint_t value
        value = obi_column_get_obiint_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'))
        if obi_errno > 0 :
            raise IndexError(line_nb, element_name)
        return PyInt_FromLong(value) 

  
cdef class OBIDMS_column_int_read(OBIDMS_column_int) :     

    def set_item(self, size_t line_nb, str element_name, obiint_t value):
        raise Exception('Column is read-only')

    def close(self):
        if obi_close_column(self.pointer) < 0 :
            raise Exception("Problem closing a column")
                   
        
cdef class OBIDMS_column_int_writable(OBIDMS_column_int) :     

    def set_item(self, size_t line_nb, str element_name, obiint_t value):
        return obi_column_set_obiint_with_elt_name(self.pointer, line_nb, element_name.encode('utf-8'), value)

    def close(self):
        if obi_truncate_and_close_column(self.pointer) < 0 :
            raise Exception("Problem closing a column")
 