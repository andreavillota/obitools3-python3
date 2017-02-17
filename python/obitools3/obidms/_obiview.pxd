#cython: language_level=3

from ._obidms cimport OBIDMS
                      
from .capi.obiview   cimport Obiview_p
from .capi.obitypes  cimport obiversion_t, index_t


cdef class OBIView:
    
    cdef Obiview_p _pointer
    cdef dict      _columns
    
    cdef __init_columns__(self)

    cpdef OBIView clone(self, 
                        str view_name, 
                        str comments=*)
    
    @staticmethod
    cdef OBIView new(OBIDMS dms, 
                      str view_name, 
                      str comments=*)

    @staticmethod
    cdef OBIView open(OBIDMS dms, 
                       str view_name)
    
    cpdef delete_column(self, str column_name)
    
    cpdef add_column(self, 
                     str column_name, 
                     obiversion_t version_number=*, 
                     str alias=*,
                     str type=*,
                     index_t nb_lines=*, 
                     index_t nb_elements_per_line=*,
                     list elements_names=*,
                     str indexer_name=*,
                     str associated_column_name=*,
                     obiversion_t associated_column_version=*,
                     str comments=*,
                     bint create=*
                    )
    
    cpdef change_column_alias(self, str current_alias, str new_alias)
    
    cpdef update_column_pointers(self)
    
    cpdef OBIView_line_selection new_selection(self,
                                               list lines=*)


cdef class OBIView_line :

    cdef index_t _index
    cdef OBIView _view


cdef class OBIView_line_selection(list):
    
    cdef OBIView _view
    cdef str     _view_name

    cdef index_t* __build_binary_list__(self)
    
    cpdef OBIView materialize(self,
                              str view_name,
                              str comments=*)
    
