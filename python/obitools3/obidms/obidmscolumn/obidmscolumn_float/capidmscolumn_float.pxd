from obitools3.obidms.obidmscolumn.capidmscolumn cimport *


cdef extern from "obidmscolumn_float.h" nogil:

    int obi_column_set_float(OBIDMS_column_p column, size_t line_nb, size_t element_idx, obifloat_t value)
    obifloat_t obi_column_get_float(OBIDMS_column_p column, size_t line_nb, size_t element_idx)
