#cython: language_level=3
 

# cdef class Column_line_bool(Column_line) :
# 
# #     cdef update_pointer(self):
# #         """
# #         Checks if the obicolumn address changed since the last call and update
# #         if need the `_column_p` and `_data_view` data structure fields.
# #         """
# #         cdef OBIDMS_column_p* column_pp
# #         column_pp = <OBIDMS_column_p*>self._pointer
# #         cdef OBIDMS_column_p column_p = column_pp[0]
# #         
# #         if column_p != self._column_p:
# #             self._column_p  = column_p
# # #             self._data_view = (<obibool_t*> (column_p.data)) + \
# # #                               self._index * column_p.header.nb_elements_per_line
#     
#     @staticmethod                      
#     cdef bool obibool_t2bool(obibool_t value):
#         cdef bool      result
#         
#         if value == OBIBool_NA :
#             result = None
#         else :
#             result = PyBool_FromLong(value)
#             
#         return result
#     
#     @staticmethod                      
#     cdef bool2obibool_t(bool value):
#         cdef obibool_t result
#         
#         if value is None:
#             result=OBIBool_NA 
#         else:
#             result= <obibool_t> <int> value
#             
#         return result
#         
# 
#     def __init__(self, Column column, index_t line_nb) :
#         """
#         Creates a new `OBIDMS_column_line_bool`
#         
#             @param column: an OBIDMS_column instance
#             @param line_nb: the line in the column 
#         """
#         
#         Column_line.__init__(self, column, line_nb)
#         self.update_pointer()
# 
#         
#         
#     cpdef bool get_bool_item_by_name(self, bytes element_name) :
#         """
#         Returns the value associated to the name `element_name` of the current line
#         
#             @param element_name: a `bytes` instance containing the name of the element
#             
#             @return: the `bool` value corresponding to the name
#         """
#         cdef char*     cname = element_name
#         cdef obibool_t value 
#         global         obi_errno
#         
#         self.update_pointer()
#         
#         cdef OBIDMS_column_p* column_pp
#         column_pp = <OBIDMS_column_p*>self._pointer
#         cdef OBIDMS_column_p column_p = column_pp[0]
# 
#         value = obi_column_get_obibool_with_elt_name(column_p,
#                                                      self._index, 
#                                                      cname)
#         
#         if obi_errno > 0 :
#             obi_errno = 0
#             raise KeyError("Cannot access to key %s" % bytes2str(element_name))
#                     
#         return Column_line_bool.obibool_t2bool(value)
# 
# 
#     cpdef bool get_bool_item_by_idx(self,index_t index):
#         """
#         Returns the value associated to the name `element_name` of the current line
#         
#             @param index: a `int` instance containing the index of the element
#             
#             @return: the `bool` value corresponding to the name
#         """
#         cdef obibool_t value  # @DuplicatedSignature
#         global obi_errno
# 
#         cdef OBIDMS_column_p* column_pp
#         column_pp = <OBIDMS_column_p*>self._pointer
#         cdef OBIDMS_column_p column_p = column_pp[0]
# 
#         self.update_pointer()
#         
#         value = obi_column_get_obibool_with_elt_idx(column_p,
#                                                     self._index, 
#                                                     index)
#         
#         if obi_errno > 0 :
#             obi_errno = 0
#             raise IndexError("Cannot access to element %d" % index)
#                     
#         return Column_line_bool.obibool_t2bool(value)
# 
#         
#     def __getitem__(self, object element_name) :
#         cdef bytes     name
#         cdef int   cindex
#         cdef obibool_t value        
#         cdef type      typearg = type(element_name)
#         cdef bool      result
#         
# 
#         if typearg == int:
#             cindex=element_name
#             if cindex < 0:
#                 cindex = self._len - cindex
#             result=self.get_bool_item_by_idx(cindex)
#         elif typearg == bytes:
#             result=self.get_bool_item_by_name(element_name)
#         elif typearg == str:
#             name = str2bytes(element_name)
#             result=self.get_bool_item_by_name(name)
#         
#         return result
#     
#     cpdef set_bool_item_by_name(self,bytes element_name,bool value):
#         """
#         Sets the value associated to the name `element_name` of the current line
#         
#             @param element_name: a `bytes` instance containing the name of the element
#             @param value: a `bool` instance of the new value
#             
#             @return: the `bool` value corresponding to the name
#         """
#         cdef char*     cname = element_name
#         cdef obibool_t cvalue 
#         
#         self.update_pointer()
#         cvalue = OBIDMS_column_line_bool.bool2obibool_t(value)
# 
#         if ( obi_column_set_obibool_with_elt_name((<OBIDMS_column_p*>self._pointer)[0], 
#                                                   self._index, 
#                                                   cname,
#                                                   cvalue) < 0 ):
#             raise KeyError("Cannot access to key %s" % bytes2str(element_name))
#                     
#     cpdef set_bool_item_by_idx(self,index_t index,bool value):
#         """
#         Sets the value associated to the name `element_name` of the current line
#         
#             @param index: a `int` instance containing the index of the element
#             @param value: a `bool` instance of the new value
#             
#             @return: the `bool` value corresponding to the name
#         """
#         cdef obibool_t cvalue  # @DuplicatedSignature
#         
#         self.update_pointer()
#         cvalue = OBIDMS_column_line_bool.bool2obibool_t(value)
# 
#         if ( obi_column_set_obibool_with_elt_idx((<OBIDMS_column_p*>self._pointer)[0],
#                                                  self._index, 
#                                                  index,
#                                                  cvalue) < 0 ):
#             raise IndexError("Cannot access to item index %d" % index)
#                     
# 
#              
#     def __setitem__(self, object element_name, object value):
#         cdef bytes     name
#         cdef int   cindex
#         cdef type      typearg = type(element_name)
#         cdef bool      result
#         
# 
#         if typearg == int:
#             cindex=element_name
#             if cindex < 0:
#                 cindex = self._len - cindex
#             self.set_bool_item_by_idx(cindex,value)
#         elif typearg == bytes:
#             self.set_bool_item_by_name(element_name,value)
#         elif typearg == str:
#             name = str2bytes(element_name)
#             self.set_bool_item_by_name(name,value)
# 
#     def __repr__(self) :
#         return str(self._column.get_line(self._index))
#     
#     def __len__(self):
#         return self._len



# cdef class Column_bool(Column):
# 
#     @staticmethod
#     def new(View view,
#             object  column_name,
#             index_t nb_elements_per_line=1,
#             object  elements_names=None,
#             object  comments=b""):
#                             
#         cdef bytes column_name_b = tobytes(column_name)
#         cdef bytes comments_b
#         cdef bytes elements_names_b
#         cdef char* elements_names_p
#         cdef Column new_column
#         
#         if comments is not None:
#             comments_b  = tobytes(comments)
#         else:
#             comments_b  = b''
# 
#         if elements_names is not None:
#             elements_names_b = b''.join([tobytes(x) for x in elements_names])
#             elements_names_p = elements_names_b
#         else:
#             elements_names_p = NULL
#                             
#         if (obi_view_add_column(view                      = view._pointer,
#                                 column_name               = column_name_b,
#                                 version_number            = -1,
#                                 alias                     = NULL,
#                                 data_type                 = OBI_BOOL,
#                                 nb_lines                  = len(view),
#                                 nb_elements_per_line      = nb_elements_per_line,
#                                 elements_names            = elements_names_p,
#                                 indexer_name              = NULL,
#                                 associated_column_name    = NULL,
#                                 associated_column_version = -1,
#                                 comments                  = comments_b,
#                                 create                    = True)<0):
#             raise RuntimeError("Cannot create column %s in view %s" % (bytes2str(column_name),
#                                                                        bytes2str(view.name)))
#         
#         view.__init_columns__()
#         new_column = self._columns[column_name]
#         
#         return new_column
#                 
#     def add_to_view(self,
#                     View view,
#                     object column_name=None,
#                     object comments=b""):
#                       
#         cdef OBIDMS_column_p column_p = (<OBIDMS_column_p*>self._pointer)[0]
#         cdef bytes alias
#         
#         if (column_name is None):
#             alias = self._alias
#         else:
#             alias = tobytes(column_name)
#                       
#         if (obi_view_add_column(view                      = view._ponter,
#                                 column_name               = column_p.header.name,
#                                 version_number            = column_p.header.version,
#                                 alias                     = alias,
#                                 data_type                 = OBI_BOOL,
#                                 nb_lines                  = column_p.header.lines_used,
#                                 nb_elements_per_line      = column_p.header.nb_elements_per_line,
#                                 elements_names            = column_p.header.elements_names,
#                                 indexer_name              = NULL,
#                                 associated_column_name    = NULL,
#                                 associated_column_version = NULL,
#                                 comments                  = tobytes(comments),
#                                 create                    = False) < 0):
#             raise RuntimeError("Cannot insert column %s (%s@%d) into view %s" %
#                                ( bytes2str(alias),
#                                  bytes2str(column_p.header.name),
#                                  column_p.header.version,
#                                  bytes2str(view.name)
#                                ))
# 
#     cpdef object get_line(self, index_t line_nb):
#         cdef obibool_t value
#         cdef object result
#         global obi_errno
# 
#         value = obi_get_bool_with_elt_idx_and_col_p_in_view(self._view._pointer, (self._pointer)[0], line_nb, 0)
#         if obi_errno > 0 :
#             raise IndexError(line_nb)
#         if value == OBIBool_NA :
#             result = None
#         else :
#             result = PyBool_FromLong(value)
#         return result
#     
#     cpdef set_line(self, index_t line_nb, object value):
#         if value is None :
#             value = OBIBool_NA
#         if obi_set_bool_with_elt_idx_and_col_p_in_view(<Obiview_p>self._view._pointer, (self._pointer)[0], line_nb, 0, <obibool_t> value) < 0:
#             raise Exception("Problem setting a value in a column")
# 
# 
# register_column_class(OBI_BOOL, Column_bool, bool)

