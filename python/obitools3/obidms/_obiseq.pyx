#cython: language_level=3

from obitools3.utils cimport bytes2str, str2bytes

from .capi.obiview cimport NUC_SEQUENCE_COLUMN, \
                           ID_COLUMN, \
                           DEFINITION_COLUMN, \
                           QUALITY_COLUMN

cdef class OBI_Seq(dict) :

    def __init__(self, str id, str seq, str definition=None) :
        self.set_id(id)
        self.set_sequence(seq)
        if definition is not None :
            self.set_definition(definition)
        
    cpdef set_id(self, str id) :
        self.id = id
        self[bytes2str(ID_COLUMN)] = id
        
    cpdef get_id(self) :
        return self.id
            
    cpdef set_definition(self, str definition) :
        self.definition = definition
        self[bytes2str(DEFINITION_COLUMN)] = definition
        
    cpdef get_definition(self) :
        return self.definition

    cpdef get_sequence(self) :
        return self.sequence

    def __str__(self) :
        return self.sequence    # or not


cdef class OBI_Nuc_Seq(OBI_Seq) :
    
    cpdef set_sequence(self, str sequence) :
        self.sequence = sequence
        self[bytes2str(NUC_SEQUENCE_COLUMN)] = sequence

    cpdef set_quality(self, object quality) :
        self.quality = quality
        self[bytes2str(QUALITY_COLUMN)] = quality

    cpdef get_quality(self) :
        return self.quality

#    cpdef str reverse_complement(self) :    TODO in C ?
#        pass


cdef class OBI_Nuc_Seq_Stored(OBIView_line) :

    # TODO store the str version of column name macros

    cpdef set_id(self, str id) :
        self[bytes2str(ID_COLUMN)] = id
        
    cpdef get_id(self) :
        return self[bytes2str(ID_COLUMN)]
            
    cpdef set_definition(self, str definition) :
        self[bytes2str(DEFINITION_COLUMN)] = definition

    cpdef get_definition(self) :
        return self[bytes2str(DEFINITION_COLUMN)]

    cpdef set_sequence(self, str sequence) :
        self[bytes2str(NUC_SEQUENCE_COLUMN)] = sequence

    cpdef get_sequence(self) :
        return self[bytes2str(NUC_SEQUENCE_COLUMN)]
    
    cpdef set_quality(self, object quality) :
        if type(quality) == list :
            self[bytes2str(QUALITY_COLUMN)] = quality
        else :  # Quality is in str form
            (((self.view).columns)[bytes2str(QUALITY_COLUMN)]).set_str_line(self.index, quality)

    cpdef get_quality(self) :
        return self[bytes2str(QUALITY_COLUMN)]

    cpdef get_str_quality(self) :
        return ((self.view).columns)[bytes2str(QUALITY_COLUMN)].get_str_line(self.index)

#    def __str__(self) :
#        return self[bytes2str(NUC_SEQUENCE_COLUMN)]    # or not
    
#    cpdef str reverse_complement(self) :    TODO in C ?
#        pass

    # TODO static method to import?
    
