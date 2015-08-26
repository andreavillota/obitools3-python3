from obitools3.obidms.obidmscolumn.capidmscolumn cimport *


cdef extern from "obidmscolumn_char.h" nogil:

    int obi_column_set_char(OBIDMS_column_p column, size_t line_nb, size_t element_idx, obichar_t* value)
    obichar_t* obi_column_get_char(OBIDMS_column_p column, size_t line_nb, size_t element_idx)
