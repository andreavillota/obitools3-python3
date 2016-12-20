#cython: language_level=3

from .capi.obidmscolumn cimport OBIDMS_column_p
from .capi.obiview      cimport Obiview_p
from .capi.obitypes     cimport obiversion_t, OBIType_t, index_t


from ._obidmscolumn_int cimport OBIDMS_column_int, \
                                OBIDMS_column_multi_elts_int
                                
from ._obidmscolumn_float cimport OBIDMS_column_float, \
                                  OBIDMS_column_multi_elts_float

from ._obidmscolumn_bool cimport OBIDMS_column_bool, \
                                 OBIDMS_column_multi_elts_bool

from ._obidmscolumn_char cimport OBIDMS_column_char, \
                                 OBIDMS_column_multi_elts_char

from ._obidmscolumn_qual cimport OBIDMS_column_qual, \
                                 OBIDMS_column_multi_elts_qual

from ._obidmscolumn_str cimport OBIDMS_column_str, \
                                OBIDMS_column_multi_elts_str

from ._obidmscolumn_seq cimport OBIDMS_column_seq, \
                                OBIDMS_column_multi_elts_seq


from ._obiview cimport OBIView

cdef class OBIDMS_column:

    cdef  str                _alias               # associated property: alias
    cdef  OBIDMS_column_p*   _pointer
    cdef  OBIView            _view
        
    cpdef close(self)
    
    @staticmethod
    cdef  object  get_subclass_type(OBIDMS_column_p column_p)


cdef class OBIDMS_column_multi_elts(OBIDMS_column):
    
    cpdef set_line(self, index_t line_nb, dict values)


cdef class OBIDMS_column_line:

    cdef OBIDMS_column _column
    cdef index_t       _index
    
cdef register_column_class(OBIType_t obitype,type classe)
