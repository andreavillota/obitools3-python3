#cython: language_level=3

from .capi.obiview      cimport obi_get_bool_with_elt_name_and_col_p_in_view, \
                                obi_get_bool_with_elt_idx_and_col_p_in_view, \
                                obi_set_bool_with_elt_name_and_col_p_in_view, \
                                obi_set_bool_with_elt_idx_and_col_p_in_view

from cpython.bool cimport bool, PyBool_FromLong
from .capi.obitypes cimport index_t, \
                            const_char_p, \
                            OBIType_t, \
                            obibool_t, \
                            OBI_BOOL, \
                            OBIBool_NA
                            
from .capi.obierrno  cimport obi_errno

from ._obidmscolumn  cimport OBIDMS_column, \
                             OBIDMS_column_line, \
                             OBIDMS_column_p, \
                             register_column_class
                             
from .capi.obidmscolumn  cimport  obi_column_get_obibool_with_elt_name, \
                                  obi_column_get_obibool_with_elt_idx, \
                                  obi_column_set_obibool_with_elt_name, \
                                  obi_column_set_obibool_with_elt_idx


from obitools3.utils cimport str2bytes, bytes2str

cdef class OBIDMS_column_line_bool(OBIDMS_column_line) :
    cdef update_pointer(self)
    
    @staticmethod
    cdef bool obibool_t2bool(obibool_t value)
    
    @staticmethod
    cdef bool2obibool_t(bool value)
    
    cpdef bool get_bool_item_by_name(self,bytes element_name)
    cpdef bool get_bool_item_by_idx(self,index_t index)
    cpdef set_bool_item_by_name(self,bytes element_name,bool value)
    cpdef set_bool_item_by_idx(self,index_t index,bool value)

      
#    cdef obibool_t [:]    _data_view

cdef class OBIDMS_column_bool(OBIDMS_column):
    cdef OBIDMS_column _new(OBIView view,
                            bytes column_name,
                            index_t nb_elements_per_line=1,
                            object elements_names=None,
                            bytes comments=b""):

    cpdef object get_line(self, index_t line_nb)
    cpdef set_line(self, index_t line_nb, object value)

