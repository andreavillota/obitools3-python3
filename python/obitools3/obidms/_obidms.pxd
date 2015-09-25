from .capi.obidms   cimport OBIDMS_p
from .capi.obitypes cimport obiversion_t, OBIType_t

cdef class OBIDMS_column
            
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
