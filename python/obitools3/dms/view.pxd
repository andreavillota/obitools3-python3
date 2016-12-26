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
                           
from obitools3.utils cimport tobytes, \
                             bytes2str, \
                             tostr
                           
from .dms cimport DMS


cdef class View:
    
    cdef DMS       _dms
    cdef Obiview_p _pointer
    cdef dict      _columns
    
    cdef __init_columns__(self)

    cpdef View clone(self, 
                     object view_name, 
                     object comments=*)
    
    @staticmethod
    cdef View _new(DMS dms, 
                   bytes view_name, 
                   bytes comments=*)

    @staticmethod
    cdef View _open(DMS dms, 
                    bytes view_name)
    
    cpdef close(self)
    
    cpdef delete_column(self, 
                        object column_name)
    
    cpdef rename_column(self, 
                        object current_name, 
                        object new_name)
    
    cdef update_column_pointers(self)
    
    cpdef OBIView_line_selection new_selection(self,
                                               list lines=*)

cdef class View_line_selection(list):
    
    cdef View  _view

    cdef index_t* __build_binary_list__(self)

    cpdef View materialize(self,
                           object view_name,
                           object comments=*)
    
cdef class View_line :

    cdef index_t _index
    cdef View _view
    

