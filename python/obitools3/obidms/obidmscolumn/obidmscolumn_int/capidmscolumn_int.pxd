from obitools3.obidms.obidmscolumn.capidmscolumn cimport *


cdef extern from "obidmscolumn_int.h" nogil:

    int obi_column_set_int_with_elt_name(OBIDMS_column_p column, size_t line_nb, char* element_name, obiint_t value);
    obiint_t obi_column_get_int_with_elt_name(OBIDMS_column_p column, size_t line_nb, char* element_name);
