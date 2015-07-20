from obitools3.obidms.capidms cimport *


cdef extern from "obidmscolumn.h" nogil:
    struct OBIDMS_column_t:
        pass

    ctypedef OBIDMS_column_t* OBIDMS_column_p 

    OBIDMS_column_p obi_create_column(OBIDMS_p dms, const char* column_name, OBIType_t type, size_t nb_elements, size_t nb_elements_per_line, const char* elements_names)

    
cdef class OBIDMS_column:
    cdef OBIDMS_column_p pointer
    cdef OBIDMS_p dms
