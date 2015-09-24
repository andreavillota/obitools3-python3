from obitools3.obidms.capidms cimport OBIDMS_p
from obitools3.obidms.capidms cimport obi_errno
from obitools3.obidms.capidms cimport OBIDMS


cdef extern from "obidmscolumn.h" nogil:
    struct OBIDMS_column_t:
        pass

    ctypedef OBIDMS_column_t* OBIDMS_column_p

    OBIDMS_column_p obi_create_column(OBIDMS_p dms, const char* column_name, OBIType_t type, size_t nb_lines, size_t nb_elements_per_line, const char* elements_names)
    size_t obi_column_get_nb_lines_used(OBIDMS_column_p column)
    const char* obi_column_get_elements_names(OBIDMS_column_p column)
    void obi_column_make_unwritable(OBIDMS_column_p column)
    OBIDMS_column_p obi_open_column(OBIDMS_p dms, const char* column_name, obiversion_t version_number)
    OBIType_t obi_column_get_type(OBIDMS_column_p column)
    int obi_close_column(OBIDMS_column_p column)
    OBIType_t obi_column_get_data_type_from_name(OBIDMS_p dms, const char* column_name)
    OBIDMS_column_p obi_clone_column(OBIDMS_p dms, const char* column_name, obiversion_t version_number, bint clone_data)
    int obi_truncate_and_close_column(OBIDMS_column_p column)
    obiversion_t obi_column_get_latest_version_from_name(OBIDMS_p dms, const char* column_name)
    OBIType_t obi_column_get_data_type_from_name(OBIDMS_p dms, const char* column_name)
    size_t obi_column_get_line_count_from_name(OBIDMS_p dms, const char* column_name)


cdef class OBIDMS_column:
    cpdef object get_item(self, line_nb, element_name)
    cpdef get_elements_names(OBIDMS_column column)
    cpdef get_data_type(OBIDMS_column column)
    cpdef get_nb_lines_used(OBIDMS_column column)
    cdef OBIDMS_column_p pointer
    cdef OBIDMS dms
    cdef str data_type   # TODO keep as OBIType_t? both?
    cdef str dms_name
    cdef str column_name
