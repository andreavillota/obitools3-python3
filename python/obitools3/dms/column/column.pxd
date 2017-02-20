#cython: language_level=3

from ..capi.obitypes     cimport index_t, \
                                 obitype_t
from ..capi.obidmscolumn cimport OBIDMS_column_p
                                                                
from ..view cimport View

cdef class Column:

    cdef  OBIDMS_column_p* _pointer
    cdef  View             _view
        
    cpdef close(self)
    
cdef class Column_line:

    cdef Column    _column
    cdef index_t   _index

    cpdef update(self, data)
    
cdef register_column_class(obitype_t obitype,
                           type classe, 
                           type matrix,
                           type python)
