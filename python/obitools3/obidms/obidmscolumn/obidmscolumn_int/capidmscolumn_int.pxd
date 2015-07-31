from obitools3.obidms.obidmscolumn.capidmscolumn cimport *


cdef extern from "obidmscolumn_int.h" nogil:

    int obi_column_set_int(OBIDMS_column_p column, size_t line_nb, size_t element_idx, obiint_t value)
    obiint_t obi_column_get_int(OBIDMS_column_p column, size_t line_nb, size_t element_idx)
