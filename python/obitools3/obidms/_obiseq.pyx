#cython: language_level=3

from obitools3.utils cimport bytes2str, str2bytes

from .capi.obiview cimport NUC_SEQUENCE_COLUMN, \
                           ID_COLUMN, \
                           DEFINITION_COLUMN, \
                           QUALITY_COLUMN
from docutils.nodes import definition


cdef str __str__ID_COLUMN__ = bytes2str(ID_COLUMN)
cdef str __str__DEFINITION_COLUMN__ = bytes2str(DEFINITION_COLUMN)
cdef str __str__QUALITY_COLUMN__ = bytes2str(QUALITY_COLUMN)
cdef str __str__NUC_SEQUENCE_COLUMN__ = bytes2str(NUC_SEQUENCE_COLUMN)


cdef class OBI_Seq(dict) :

    def __init__(self, str    id, 
                       object seq, 
                       str    definition=None,
                       dict   tags=None) :
        
        if tags is not None:
            self.update(tags)
            
        self._id = id
        self._seq = seq
        
        if definition is not None :
            self._definition = definition
        else:
            self._definition = None
            
            
            
    def __getitem__(self,str key):
        if key == __str__ID_COLUMN__:
            return self._id
        elif key == __str__DEFINITION_COLUMN__:
            return self._definition
        else:
            return dict.__getitem__(self,key)
        
    def __setitem__(self,str key,object value):
        if key == __str__ID_COLUMN__:
            self._id=value
        elif key == __str__DEFINITION_COLUMN__:
            self._definition=value
        else:
            dict.__setitem__(self,key,value)
        
    # sequence id property getter and setter
    @property
    def id(self):  # @ReservedAssignment
        return self._id
    @id.setter
    def id(self, str new_id):  # @ReservedAssignment @DuplicatedSignature
        self._id = new_id

    # sequence property getter and setter
    @property
    def seq(self):
        return self._seq
    @seq.setter
    def seq(self, object new_seq):  # @DuplicatedSignature
        self._seq = new_seq
    #    self["SEQ"] = new_seq   # TODO discuss

    # sequence definition property getter and setter
    @property
    def definition(self):
        return self._definition
    @definition.setter
    def definition(self, object new_definition):  # @DuplicatedSignature
        self._definition = new_definition


cdef class OBI_Nuc_Seq(OBI_Seq) :
    
    def __init__(self, str    id, 
                       object seq, 
                       str    quality=None,
                       str    definition=None,
                       dict   tags=None) :
        OBI_Seq.__init__(self,id,seq,tags)
        if quality is not None:
            self._quality=quality
        else:
            self._quality=None
            

    
    def __getitem__(self,str key):
        if key == __str__NUC_SEQUENCE_COLUMN__:
            return self._seq
        elif key == __str__QUALITY_COLUMN__:
            return self._quality
        else:
            return OBI_Seq.__getitem__(self,key)
        
    def __setitem__(self,str key, object value):
        if key == __str__NUC_SEQUENCE_COLUMN__:
            self._seq = value
        elif key == __str__QUALITY_COLUMN__:
            self._quality=value
        else:
            OBI_Seq.__setitem__(self,key,value)
        
    
        
    cpdef object get_str_quality(self) :    # TODO not ideal. Make quality_int and quality_str properties
        return self._quality
    
    # nuc sequence property getter and setter
    @property
    def seq(self):
        return self._seq
    @seq.setter
    def seq(self, object new_seq):  # @DuplicatedSignature
        self._seq = new_seq
#        self[bytes2str(NUC_SEQUENCE_COLUMN)] = new_seq

    # sequence quality property getter and setter
    @property
    def quality(self):
        return self._quality
    @quality.setter
    def quality(self, object new_quality):  # @DuplicatedSignature
        self._quality = new_quality
#        self[bytes2str(QUALITY_COLUMN)] = new_quality

#    cpdef str reverse_complement(self) :    TODO in C ?
#        pass


cdef class OBI_Nuc_Seq_Stored(OBIView_line) :

    # TODO store the str version of column name macros?

    # sequence id property getter and setter
    @property
    def id(self):               # @ReservedAssignment @DuplicatedSignature
        return self[__str__ID_COLUMN__]
    
    @id.setter
    def id(self, str new_id):   # @ReservedAssignment @DuplicatedSignature
        self[__str__ID_COLUMN__] = new_id

    # sequence definition property getter and setter
    @property
    def definition(self):
        return self[__str__DEFINITION_COLUMN__]
    
    @definition.setter
    def definition(self, str new_def): # @DuplicatedSignature
        self[__str__DEFINITION_COLUMN__] = new_def

    # nuc_seq property getter and setter
    @property
    def nuc_seq(self):
        return self[__str__NUC_SEQUENCE_COLUMN__]
    
    @nuc_seq.setter
    def nuc_seq(self, object new_seq): # @DuplicatedSignature
        self[__str__NUC_SEQUENCE_COLUMN__] = new_seq

    # quality property getter and setter
    @property
    def quality(self):
        return self[__str__QUALITY_COLUMN__]
    
    @quality.setter
    def quality(self, object new_qual): # @DuplicatedSignature
        if (type(new_qual) == list) or (new_qual is None) : # TODO check that quality column exists
            self[__str__QUALITY_COLUMN__] = new_qual
        else :  # Quality is in str form
            (((self._view).columns)[__str__QUALITY_COLUMN__]).set_str_line(self._index, new_qual)

    cpdef object get_str_quality(self) :    # TODO not ideal. Make quality_int and quality_str properties
        return ((self._view).columns)[__str__QUALITY_COLUMN__].get_str_line(self._index)
    
#    cpdef str reverse_complement(self) :    TODO in C ?
#        pass

    # TODO static method to import OBI_Nuc_Seq to OBI_Nuc_Seq_Stored ?
    
