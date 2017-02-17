#cython: language_level=3

from .capi.obitypes cimport index_t

from ._obiseq cimport OBI_Nuc_Seq, OBI_Nuc_Seq_Stored

from .capi.obiview cimport obi_new_view_nuc_seqs, \
                           obi_open_view

from obitools3.utils cimport str2bytes


cdef class OBIView_NUC_SEQS(OBIView):
       
    cpdef OBIView clone(self, 
                        str new_view_name,
                        str comments=""):
                          
        cdef OBIView view = OBIView_NUC_SEQS(987654)
                                
        view._pointer = obi_new_view_nuc_seqs(self._pointer.dms, 
                                              str2bytes(new_view_name), 
                                              self._pointer, 
                                              NULL, 
                                              str2bytes(comments),
                                              False)
        
        if view._pointer == NULL :
            raise RuntimeError("Error : Cannot clone view %s into view %s" 
                               % (str(self.name), new_view_name))
        
        view.__init_columns__()
        
        return view
    
    
    @staticmethod
    cdef OBIView new(OBIDMS dms, 
                     str view_name, 
                     str comments=""):

        cdef OBIView view = OBIView_NUC_SEQS(987654)  # @DuplicatedSignature
                                
        view._pointer = obi_new_view_nuc_seqs(dms._pointer, 
                                              str2bytes(view_name), 
                                              NULL, 
                                              NULL, 
                                              str2bytes(comments),
                                              False)
        
        if view._pointer == NULL :
            raise RuntimeError("Error : Cannot create view %s" % view_name)
        
        view.__init_columns__()
        
        return view


    @staticmethod
    cdef OBIView open(OBIDMS dms, 
                      str view_name):

        cdef OBIView view = OBIView_NUC_SEQS(987654)  # @DuplicatedSignature
                
        view._pointer = obi_open_view(dms._pointer, 
                                      str2bytes(view_name))                

        if view._pointer == NULL :
            raise RuntimeError("Error : Cannot open view %s" % view_name)
        
        view.__init_columns__()

        return view


    cpdef OBIView_line_selection new_selection(self, list lines=None):
        return OBIView_NUC_SEQS_line_selection(self, lines)


    def __getitem__(self, object item) :
        if type(item) == str :
            return (self._columns)[item]
        elif type(item) == int :
            return OBI_Nuc_Seq_Stored(self, item)
    
    
    def __setitem__(self, index_t line_idx, OBI_Nuc_Seq sequence_obj) :
        for key in sequence_obj :
            self[line_idx][key] = sequence_obj[key]


cdef class OBIView_NUC_SEQS_line_selection(OBIView_line_selection):

    cpdef OBIView materialize(self,
                              str view_name,
                              str comments=""):
                              
        cdef OBIView view = OBIView_NUC_SEQS(987654)
                                
        view._pointer = obi_new_view_nuc_seqs(self._view._pointer.dms, 
                                              str2bytes(view_name), 
                                              self._view._pointer, 
                                              self.__build_binary_list__(), 
                                              str2bytes(comments), 
                                              False)
        
        if view._pointer == NULL :
            raise RuntimeError("Error : Cannot clone view %s into view %s" 
                               % (str(self.name), view_name))
        
        view.__init_columns__()
        
        return view
