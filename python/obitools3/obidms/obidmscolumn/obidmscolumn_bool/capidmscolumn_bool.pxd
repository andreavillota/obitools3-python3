from obitools3.obidms.obidmscolumn.capidmscolumn cimport *


cdef extern from "obidmscolumn_bool.h" nogil:

    int obi_column_set_bool(OBIDMS_column_p column, size_t line_nb, size_t element_idx, obibool_t value)
    obibool_t obi_column_get_bool(OBIDMS_column_p column, size_t line_nb, size_t element_idx)
