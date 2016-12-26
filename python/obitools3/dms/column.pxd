#cython: language_level=3

from .capi.obidmscolumn cimport OBIDMS_column_p, \
                                OBIDMS_column_header_p, \
                                obi_close_column, \
                                obi_column_prepare_to_get_value
                                
from .capi.obiview      cimport Obiview_p, \
                                obi_view_get_pointer_on_column_in_view
                                
from .capi.obitypes     cimport obiversion_t, \
                                OBIType_t, \
                                index_t, \
                                name_data_type
                                
from .capi.obiutils     cimport obi_format_date

from .view cimport View

cdef class Column:

    cdef  bytes              _alias               # associated property: alias
    cdef  OBIDMS_column_p*   _pointer
    cdef  OBIView            _view
        
    cpdef close(self)
    
    @staticmethod
    cdef type get_subclass_type(OBIDMS_column_p column_p)

cdef class Column_line:

    cdef OBIDMS_column    _column
    cdef OBIDMS_column_p  _column_p
    cdef OBIDMS_column_p* _column_pp
    cdef index_t          _index
    cdef int              _len

    cpdef update(self, data)
    
cdef register_column_class(OBIType_t obitype,type classe, type python)
