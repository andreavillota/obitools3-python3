#cython: language_level=3

from .capi.obidms       cimport OBIDMS_p
from .capi.obidmscolumn cimport OBIDMS_column_p
from .capi.obitypes     cimport index_t
from ._obitaxo          cimport OBI_Taxonomy
from ._obiview          cimport OBIView, OBIView_line_selection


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
    
        
cdef class OBIDMS:

    cdef OBIDMS_p _pointer
    
    cpdef close(self)
    cpdef OBI_Taxonomy open_taxonomy(self, str taxo_name)
