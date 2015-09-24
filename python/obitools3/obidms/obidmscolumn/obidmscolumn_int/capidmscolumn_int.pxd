from obitools3.obidms.capitypes cimport obiint_t
from obitools3.obidms.obidmscolumn.capidmscolumn cimport OBIDMS_column_p
from obitools3.obidms.obidmscolumn.capidmscolumn cimport OBIDMS_column

cdef extern from "obidmscolumn_int.h" nogil:
    int obi_column_set_obiint_with_elt_name(OBIDMS_column_p column, size_t line_nb, char* element_name, obiint_t value);
    obiint_t obi_column_get_obiint_with_elt_name(OBIDMS_column_p column, size_t line_nb, char* element_name);

cdef class OBIDMS_column_int(OBIDMS_column):

    #cpdef get_item(self, size_t line_nb, str element_name)
    
cdef class OBIDMS_column_int_read(OBIDMS_column_int):
     
#    cpdef set_item(self, size_t line_nb, str element_name, obiint_t value)
#    cpdef close(self)

cdef class OBIDMS_column_int_writable(OBIDMS_column_int):
     
#    cpdef set_item(self, size_t line_nb, str element_name, obiint_t value)
#    cpdef close(self)