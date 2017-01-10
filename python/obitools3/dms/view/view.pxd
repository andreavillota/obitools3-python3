#cython: language_level=3

from ..capi.obiview cimport Obiview_p
from ..capi.obitypes cimport index_t, \
                             obitype_t

from ..object cimport OBIObject                          
from ..dms cimport DMS

from ..column.column cimport Column



cdef class View(OBIObject):
    
    cdef DMS       _dms
    cdef Obiview_p _pointer
    
    cpdef delete_column(self, 
                        object column_name)
    
    cpdef rename_column(self, 
                        object current_name, 
                        object new_name)
        
    cpdef View_line_selection new_selection(self,
                                            list lines=*)

cdef class Line_selection(list):
    
    cdef View  _view

    cdef index_t* __build_binary_list__(self)

    cpdef View materialize(self,
                           object view_name,
                           object comments=*)
    
cdef class Line :

    cdef index_t _index
    cdef View    _view
    

