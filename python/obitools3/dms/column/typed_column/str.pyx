#cython: language_level=3


from ..column cimport register_column_class

from ...view.view cimport View

from obitools3.utils cimport str2bytes, bytes2str, tobytes

from ...capi.obiview cimport obi_get_str_with_elt_name_and_col_p_in_view, \
                             obi_get_str_with_elt_idx_and_col_p_in_view, \
                             obi_set_str_with_elt_name_and_col_p_in_view, \
                             obi_set_str_with_elt_idx_and_col_p_in_view

from ...capi.obierrno     cimport obi_errno
from ...capi.obitypes     cimport OBI_STR, OBIStr_NA, const_char_p


cdef class Column_str(Column):

    @staticmethod
    def new(View    view,
            object  column_name,
            index_t nb_elements_per_line=1,
            object  elements_names=None,
            object  comments=b""):
        
        return Column.new_column(view, column_name, OBI_STR,
                                 nb_elements_per_line=nb_elements_per_line, 
                                 elements_names=elements_names, 
                                 comments=comments)


    cpdef object get_line(self, index_t line_nb):
        cdef const_char_p value
        cdef object       result
        global      obi_errno
        value = obi_get_str_with_elt_idx_and_col_p_in_view(self._view.pointer(), self.pointer(), line_nb, 0)
        if obi_errno > 0 :
            raise IndexError(line_nb)
        print(value == NULL)
        if value == OBIStr_NA :
            result = None
        else :
            result = <bytes> value      # NOTE: value is not freed because the pointer points to a mmapped region in an AVL data file.
        return result


    cpdef set_line(self, index_t line_nb, object value):
        cdef char* value_b
        cdef bytes value_bytes
        
        if value is None :
            value_b = <char*>OBIStr_NA
        else :
            value_bytes = tobytes(value)
            value_b = <char*>value_bytes

        if obi_set_str_with_elt_idx_and_col_p_in_view(self._view.pointer(), self.pointer(), line_nb, 0, value_b) < 0:
            raise Exception("Problem setting a value in a column")
 
 
cdef class Column_multi_elts_str(Column_multi_elts):
 
    cpdef object get_item(self, index_t line_nb, object elt_id) :
        cdef const_char_p value
        cdef object       result
        global            obi_errno
        if type(elt_id) == int :
            value = obi_get_str_with_elt_idx_and_col_p_in_view(self._view.pointer(), self.pointer(), line_nb, elt_id)
        else :
            elt_name = tobytes(elt_id)
            value = obi_get_str_with_elt_name_and_col_p_in_view(self._view.pointer(), self.pointer(), line_nb, elt_name)
        print(value == NULL)
        if obi_errno > 0 :
            raise IndexError(line_nb, elt_id)
        if value == OBIStr_NA :
            result = None
        else :
            result = <bytes> value      # NOTE: value is not freed because the pointer points to a mmapped region in an AVL data file.
        return result


    cpdef object get_line(self, index_t line_nb) :
        cdef const_char_p value
        cdef object       value_in_result
        cdef dict         result
        cdef index_t      i
        cdef bint         all_NA
        global            obi_errno
        result = {}
        all_NA = True
        for i in range(self.nb_elements_per_line) :
            value = obi_get_str_with_elt_idx_and_col_p_in_view(self._view.pointer(), self.pointer(), line_nb, i)
            print(value == NULL)
            if obi_errno > 0 :
                raise IndexError(line_nb)
            if value == OBIStr_NA :
                value_in_result = None
            else :
                value_in_result = <bytes> value    
            result[self.elements_names[i]] = value_in_result
            if all_NA and (value_in_result is not None) :
                all_NA = False
        if all_NA :
            result = None
        return result


    cpdef set_item(self, index_t line_nb, object elt_id, object value):
        cdef bytes elt_name
        cdef char* value_b
        cdef bytes value_bytes

        if value is None :
            value_b = <char*>OBIStr_NA
        else :
            value_bytes = tobytes(value)
            value_b = <char*>value_bytes
                
        if type(elt_id) == int :
            if obi_set_str_with_elt_idx_and_col_p_in_view(self._view.pointer(), self.pointer(), line_nb, elt_id, <char*>value_b) < 0:
                raise Exception("Problem setting a value in a column")
        else :
            elt_name = tobytes(elt_id)
            if obi_set_str_with_elt_name_and_col_p_in_view(self._view.pointer(), self.pointer(), line_nb, elt_name, <char*>value_b) < 0:
                raise Exception("Problem setting a value in a column")


def register_class():
    register_column_class(OBI_STR, False, Column_str, bytes)    # TODO str?
    register_column_class(OBI_STR, True, Column_multi_elts_str, bytes)    # TODO str?

