#cython: language_level=3

from .capi.obitypes cimport index_t


cdef class OBIView_NUC_SEQS(OBIView):
    
    
    def __getitem__(self, object item) :
        if type(item) == str :
            return (self._columns)[item]
        elif type(item) == int :
            return OBI_Nuc_Seq_Stored(self, item)
    
    
    def __setitem__(self, index_t line_idx, OBI_Nuc_Seq sequence_obj) :
        for key in sequence_obj :
            self[line_idx][key] = sequence_obj[key]

