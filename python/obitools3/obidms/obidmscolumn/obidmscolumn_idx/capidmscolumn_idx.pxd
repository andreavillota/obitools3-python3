from obitools3.obidms.obidmscolumn.capidmscolumn cimport *


cdef extern from "obidmscolumn_idx.h" nogil:

    int obi_column_set_idx(OBIDMS_column_p column, size_t line_nb, size_t element_idx, obiidx_t value)
    obiidx_t obi_column_get_idx(OBIDMS_column_p column, size_t line_nb, size_t element_idx)
