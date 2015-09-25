from obitools3.obidms.capi.obidms       cimport OBIDMS_p
from obitools3.obidms.capi.obierrno     cimport obi_errno
from obitools3.obidms.capi.obidmscolumn cimport OBIDMS_column_p


cdef class OBIDMS


cdef class OBIDMS_column:

    cdef OBIDMS_column_p pointer
    cdef OBIDMS dms
    cdef str data_type   # TODO keep as OBIType_t? both?
    cdef str dms_name
    cdef str column_name

    cpdef object get_item(self, size_t line_nb, str element_name)
    cpdef list   get_elements_names(self)
    cpdef str    get_data_type(self)
    cpdef size_t get_nb_lines_used(self)
