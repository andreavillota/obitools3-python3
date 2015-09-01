from obitools3.obidms.obidmscolumn.capidmscolumn cimport *


cdef extern from "obidmscolumn_idx.h" nogil:

    int obi_column_set_obiidx_with_elt_name(OBIDMS_column_p column, size_t line_nb, char* element_name, obiidx_t value);
    obiidx_t obi_column_get_obiidx_with_elt_name(OBIDMS_column_p column, size_t line_nb, char* element_name);
