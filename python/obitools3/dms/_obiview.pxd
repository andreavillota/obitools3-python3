#cython: language_level=3

from .capi.obitypes cimport obiversion_t, \
                            index_t, \
                            only_ATGC

from .capi.obiview cimport Obiview_p, \
                           Obiview_infos_p, \
                           Alias_column_pair_p, \
                           obi_new_view_nuc_seqs, \
                           obi_new_view, \
                           obi_new_view_cloned_from_name, \
                           obi_new_view_nuc_seqs_cloned_from_name, \
                           obi_view_map_file, \
                           obi_view_unmap_file, \
                           obi_open_view,  \
                           obi_view_delete_column, \
                           obi_view_add_column, \
                           obi_view_create_column_alias, \
                           obi_view_get_column, \
                           obi_view_get_pointer_on_column_in_view, \
                           obi_save_and_close_view, \
                           VIEW_TYPE_NUC_SEQS, \
                           NUC_SEQUENCE_COLUMN, \
                           ID_COLUMN, \
                           DEFINITION_COLUMN, \
                           QUALITY_COLUMN
                           
from ._obidmscolumn cimport OBIDMS_column_p, \
                            OBIDMS_column
                           
from ._obidms cimport OBIDMS
from obitools3.utils cimport tobytes, \
                             bytes2str, \
                             tostr

cdef class OBIView:
    
    cdef OBIDMS    _dms
    cdef Obiview_p _pointer
    cdef dict      _columns
    
    cdef __init_columns__(self)

    cpdef OBIView clone(self, 
                        view_name, 
                        comments=*)
    
    @staticmethod
    cdef OBIView _new(OBIDMS dms, 
                      bytes view_name, 
                      bytes comments=*)

    @staticmethod
    cdef OBIView _open(OBIDMS dms, 
                       bytes view_name)
    
    cpdef delete_column(self, column_name)
    cpdef add_column(self, 
                     str column_name, 
                     obiversion_t version_number=*, 
                     object alias=*,
                     object type=*,
                     index_t nb_lines=*, 
                     index_t nb_elements_per_line=*,
                     list elements_names=*,
                     object indexer_name=*,
                     object associated_column_name=*,
                     obiversion_t associated_column_version=*,
                     object comments=*,
                     bint create=*
                     )
    
    
    cpdef change_column_alias(self, bytes current_alias, bytes new_alias)
    cdef update_column_pointers(self)
    
    cpdef OBIView_line_selection new_selection(self,
                                               list lines=*)

cdef class OBIView_line_selection(list):
    
    cdef OBIView _view
    cdef str     _view_name

    cdef index_t* __build_binary_list__(self)
    cpdef OBIView materialize(self,
                              str view_name,
                              str comments=*)
    
cdef class OBIView_line :

    cdef index_t _index
    cdef OBIView _view
    

