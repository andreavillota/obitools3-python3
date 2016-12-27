#cython: language_level=3

from .capi.obiview cimport Obiview_p
from .capi.obitypes cimport index_t, \
                            obitype_t
                          
from .dms cimport DMS
from .column cimport Column



cdef class View:
    
    cdef DMS       _dms
    cdef Obiview_p _pointer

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
    
    cpdef get_column(self,
                     object column_name)
    
    cpdef delete_column(self, 
                        object column_name)
    
    cpdef rename_column(self, 
                        object current_name, 
                        object new_name)
        
    cpdef View_line_selection new_selection(self,
                                            list lines=*)

cdef class View_line_selection(list):
    
    cdef View  _view

    cdef index_t* __build_binary_list__(self)

    cpdef View materialize(self,
                           object view_name,
                           object comments=*)
    
cdef class View_line :

    cdef index_t _index
    cdef View    _view
    

