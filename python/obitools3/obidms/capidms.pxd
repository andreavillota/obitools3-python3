from obitools3.obidms.obidmscolumn.capidmscolumn cimport OBIDMS_column
from obitools3.obidms.capitypes cimport OBIType_t, obiversion_t

cdef extern from *:
    ctypedef char* const_char_p "const char*"

cdef extern from "obierrno.h" nogil:
    extern int obi_errno

cdef extern from "obidms.h" nogil:
    struct OBIDMS_t:
        pass

    ctypedef OBIDMS_t* OBIDMS_p 

    OBIDMS_p obi_dms(const_char_p dms_name)
    int obi_close_dms(OBIDMS_p dms)
            
cdef class OBIDMS:

    cdef OBIDMS_p pointer
    cdef str dms_name
    
    cpdef dict list(self)
    
    cpdef OBIDMS_column open_column(self,                   
                                    str column_name,     
                                    bint create=*, 
                                    bint clone=*, bint clone_data=*,
                                    obiversion_t version_number=*, 
                                    OBIType_t data_type=*,     
                                    size_t nb_lines=*, 
                                    size_t nb_elements_per_line=*, 
                                    str elements_names=*)
