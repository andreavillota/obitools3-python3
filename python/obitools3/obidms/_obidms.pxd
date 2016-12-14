#cython: language_level=3

from .capi.obidms       cimport OBIDMS_p
from .capi.obidmscolumn cimport OBIDMS_column_p
from .capi.obiview      cimport Obiview_p
from .capi.obitypes     cimport obiversion_t, OBIType_t, index_t
from ._obitaxo          cimport OBI_Taxonomy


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




cdef class OBIView_line :

    cdef index_t _index
    cdef OBIView _view


cdef class OBIView_line_selection(list):
    
    cdef OBIView _view
    cdef str     _view_name
    
        
cdef class OBIDMS:

    cdef OBIDMS_p _pointer
    
    cpdef close(self)
    cpdef OBI_Taxonomy open_taxonomy(self, str taxo_name)
    
    cpdef OBIView new_view(self, str view_name, str view_type=*, bint quality_column=*, str comments=*)
    cpdef OBIView clone_view(self, str view_name, object view_to_clone, str comments=*)
    cpdef OBIView clone_view_with_line_selection(self, str view_name, OBIView_line_selection line_selection, str comments=*)
    
    cpdef dict read_view_infos(self, str view_name)
#    cpdef dict read_views(self)    TODO

