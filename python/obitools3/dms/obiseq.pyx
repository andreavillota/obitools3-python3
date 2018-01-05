#cython: language_level=3

from obitools3.utils cimport bytes2str, str2bytes, tostr, tobytes

from obitools3.dms.view.view cimport View

from .capi.obitypes cimport index_t

from .capi.obiview cimport NUC_SEQUENCE_COLUMN, \
                           ID_COLUMN, \
                           DEFINITION_COLUMN, \
                           QUALITY_COLUMN, \
                           COUNT_COLUMN

from .capi.obiutils cimport reverse_complement_sequence

from cpython cimport array
import array

from copy import deepcopy


cdef class Seq(dict) :
    def __init__(self, object id, object seq, object definition=None, object quality=None, int offset=-1, object tags=None) :
        cdef object k 
        cdef bytes k_b
        self[ID_COLUMN] = tobytes(id)
        self.seq = tobytes(seq)
        if definition is not None :
            self.definition = tobytes(definition)
        self._annotations = {}
        if tags is not None :
            for k in tags:
                k_b = tobytes(k)
                self[k_b] = tags[k]

    @staticmethod
    def new_from_stored(Seq_Stored seq_to_clone) :
        cdef Seq  new_seq
        new_seq = Seq(seq_to_clone.id, seq_to_clone.seq, definition=seq_to_clone.definition, quality=seq_to_clone.quality, tags=seq_to_clone)
        return new_seq

    def __contains__(self, object key):
        return dict.__contains__(self, tobytes(key))
            
    def __str__(self):
        return tostr(self[NUC_SEQUENCE_COLUMN])
    
    # sequence id property getter and setter
    @property
    def id(self):  # @ReservedAssignment
        return self[ID_COLUMN]
    
    @id.setter
    def id(self, object new_id):  # @ReservedAssignment @DuplicatedSignature
        self[ID_COLUMN] = tobytes(new_id)

    # sequence annotations property getter and setter
    @property
    def annotations(self):  # @ReservedAssignment
        return self._annotations
    
    @annotations.setter
    def annotations(self, object annotations):  # @ReservedAssignment @DuplicatedSignature
        self._annotations = annotations
        
    # sequence property getter and setter
    @property
    def seq(self):
        return self[b"SEQ"]
    
    @seq.setter
    def seq(self, object new_seq):  # @DuplicatedSignature
        self[b"SEQ"] = tobytes(new_seq)
        
    # sequence definition property getter and setter
    @property
    def definition(self):
        return self[DEFINITION_COLUMN]
    
    @definition.setter
    def definition(self, object new_definition):  # @DuplicatedSignature
        self[DEFINITION_COLUMN] = tobytes(new_definition)
        
        
cdef class Nuc_Seq(Seq) :

    def __init__(self, object id, object seq, object definition=None, object quality=None, int offset=-1, object tags=None) :
        cdef object k 
        cdef bytes k_b
        self[ID_COLUMN] = tobytes(id)
        self.seq = tobytes(seq)
        if definition is not None :
            self.definition = tobytes(definition)
        if quality is not None:
            self.quality = quality
            if type(quality) == list:   # TODO discuss
                self._quality_array = array.array('d', quality)
        self._annotations = {}
        self._reverse_complement = NULL  # TODO unnecessary?
        if tags is not None:
            for k in tags:
                k_b = tobytes(k)
                self[k_b] = tags[k]

    @staticmethod
    def new_from_stored(Nuc_Seq_Stored seq_to_clone) :
        cdef Nuc_Seq new_seq
        new_seq = Nuc_Seq(seq_to_clone.id, seq_to_clone.seq, definition=seq_to_clone.definition, quality=seq_to_clone.quality, tags=seq_to_clone)
        return new_seq

    # nuc sequence property getter and setter
    @property
    def seq(self):
        return self[NUC_SEQUENCE_COLUMN]
    
    @seq.setter
    def seq(self, object new_seq):  # @DuplicatedSignature
        self[NUC_SEQUENCE_COLUMN] = tobytes(new_seq)
        
    # sequence quality property getter and setter
    @property
    def quality(self):
        return self[QUALITY_COLUMN]
    
    @quality.setter
    def quality(self, object new_quality):  # @DuplicatedSignature
        self[QUALITY_COLUMN] = new_quality

    # sequence quality array property getter and setter
    @property
    def quality_array(self):
        return self._quality_array

    # reverse complement property getter
    @property
    def reverse_complement(self):
        cdef bytes rev_comp
        if self._reverse_complement == NULL:
            rev_comp = self.build_reverse_complement()
            self._reverse_complement = rev_comp
        return self._reverse_complement

    def __str__(self):
        return tostr(self[NUC_SEQUENCE_COLUMN])

    cpdef bytes build_reverse_complement(self) :
        cdef bytes rev_comp
        rev_comp = deepcopy(self[NUC_SEQUENCE_COLUMN]).lower()
        return <bytes>reverse_complement_sequence(rev_comp)


# TODO DISCUSS
   # sequence quality (character string format) property getter and setter
#     @property
#     def quality_str(self):
#         return self[QUALITY_COLUMN]
#     
#     @quality.setter
#     def quality_str(self, list new_quality):  # @DuplicatedSignature
#         self[QUALITY_COLUMN] = new_quality
        


cdef class Seq_Stored(Line) :
    
    # sequence id property getter and setter
    @property
    def id(self):               # @ReservedAssignment @DuplicatedSignature
        return self._view.get_column(ID_COLUMN).get_line(self.index)
    
    @id.setter
    def id(self, object new_id):   # @ReservedAssignment @DuplicatedSignature
        self._view.get_column(ID_COLUMN).set_line(self._index, tobytes(new_id))
        
    # sequence definition property getter and setter
    @property
    def definition(self):
        return self._view.get_column(DEFINITION_COLUMN).get_line(self.index)
    
    @definition.setter
    def definition(self, object new_def): # @DuplicatedSignature
        self._view.get_column(DEFINITION_COLUMN).set_line(self._index, tobytes(new_def))


cdef class Nuc_Seq_Stored(Seq_Stored) :
    
    def __init__(self, View view, index_t line_nb) :
        self = Seq_Stored.__init__(self, view, line_nb)
        self._reverse_complement = NULL    # TODO unnecessary?
    
    cpdef set_quality_int(self, list new_qual):
        self._view.get_column(QUALITY_COLUMN).set_line(self.index, new_qual)

    cpdef set_quality_char(self, bytes new_qual, int offset=-1):
        self._view.get_column(QUALITY_COLUMN).set_str_line(self.index, new_qual, offset=offset)
    
    # seq property getter and setter
    @property
    def seq(self):
        return self._view.get_column(NUC_SEQUENCE_COLUMN).get_line(self.index)
    
    @seq.setter
    def seq(self, object new_seq): # @DuplicatedSignature
        self._view.get_column(NUC_SEQUENCE_COLUMN).set_line(self.index, tobytes(new_seq))
        
    # quality property getter and setter
    @property
    def quality(self):
        return self._view.get_column(QUALITY_COLUMN).get_line(self.index)
    
    @quality.setter
    def quality(self, object new_qual): # @DuplicatedSignature
        if (new_qual is None) or (type(new_qual) == list) : # TODO check that quality column exists
            self._view.get_column(QUALITY_COLUMN).set_line(self._index, new_qual)
        elif (type(new_qual) == str) or (type(new_qual) == bytes)  :  # Quality is in str form
            self._view.get_column(QUALITY_COLUMN).set_str_line(self._index, tobytes(new_qual))
        else :
            raise Exception("Sequence quality in unrecognized format")
            
    # quality character string property getter
    @property
    def quality_str(self):
        return self._view.get_column(QUALITY_COLUMN).get_str_line(self._index)  

    # reverse complement property getter
    @property
    def reverse_complement(self):
        cdef bytes rev_comp
        if self._reverse_complement == NULL:
            rev_comp = self.build_reverse_complement()
            self._reverse_complement = rev_comp
        return self._reverse_complement
    
    def __str__(self):
        return tostr(self._view.get_column(NUC_SEQUENCE_COLUMN).get_line(self.index))

    def __len__(self):
        return len(self._view.get_column(NUC_SEQUENCE_COLUMN).get_line(self.index))

    cpdef bytes build_reverse_complement(self) :
        cdef bytes rev_comp
        rev_comp = deepcopy(self[NUC_SEQUENCE_COLUMN]).lower()
        return <bytes>reverse_complement_sequence(rev_comp)

    
    # TODO static method to import OBI_Nuc_Seq to OBI_Nuc_Seq_Stored ?
    
    