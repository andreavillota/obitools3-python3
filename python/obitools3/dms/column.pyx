#cython: language_level=3

from .dms  cimport __OBIDMS_COLUMN_CLASS__


cdef class Column :
    """
    The obitools3.dms.column.Column class wraps a c instance of a column in the context of a View 
    """
    
    # Note: should only be initialized through a subclass
    def __init__(self,
                 View view,
                 object name):
        '''
        Create a new OBDMS column objected referring to a already created column
        in the context of a view. 
        
        This constructor is normally only called by subclass constructor.
        
            @param view: The view object containing the column.
            @type  view: OBIView
            @param name: The name of the column in the view
            @type  name: a `str` or a `bytes`
        '''
        
        cdef OBIDMS_column_p* column_pp

        # Check that the class is only created as a subclass instance
        if type(self)==Column or not isinstance(self, Column):
            raise RuntimeError('OBIDMS.Column constructor cannot be called directly')
        
        column_pp = obi_view_get_pointer_on_column_in_view(view._pointer, 
                                                           tobytes(column_alias))
        
        # Fill structure
        self._alias    = column_alias
        self._pointer  = column_pp
        self._view     = view
        
    def __len__(self):
        '''
        implements the len() function for the Column class
        
            @rtype: `int`
        '''
        return self.lines_used
    
    def __sizeof__(self):
        '''
        returns the size of the C object wrapped by the Column instance
        '''
        cdef OBIDMS_column_header_p header = self._pointer[0].header
        return header.header_size + header.data_size
    
    def __iter__(self):
        cdef index_t line_nb  

        for line_nb in range(self.lines_used):
            yield self[line_nb]
                
    def __str__(self) :
        cdef str to_print
        to_print = ''
        for line in self :
            to_print = to_print + str(line) + "\n"
        return to_print

    def __repr__(self) :
        return b"%s, original name: %s, version %d, data type: %d" % (
                    self._alias,
                    self.original_name,
                    self.version,
                    self.data_type
                )
        
    cpdef close(self):
        if obi_close_column((self._pointer)[0]) < 0 :
            raise Exception("Problem closing a column")

    # Column alias property getter and setter
    @property
    def alias(self):
        return self._alias
    @alias.setter
    def alias(self, new_alias):  # @DuplicatedSignature
        self._view.change_column_alias(self._alias, new_alias)

    # elements_names property getter
    @property
    def elements_names(self):
        return (((self._pointer)[0].header).elements_names).split(b';')

    # nb_elements_per_line property getter
    @property
    def nb_elements_per_line(self):
        return ((self._pointer)[0].header).nb_elements_per_line

    # data_type property getter
    @property
    def data_type(self):
        return name_data_type(((self._pointer)[0].header).returned_data_type)

    # original_name property getter
    @property
    def original_name(self):
        return ((self._pointer)[0].header).name

    # version property getter
    @property
    def version(self):
        return ((self._pointer)[0].header).version

    # lines_used property getter
    @property
    def lines_used(self):
        return (self._pointer)[0].header.lines_used

    # comments property getter
    @property
    def comments(self):
        return (self._pointer)[0].header.comments
    
    # creation_date property getter
    @property
    def creation_date(self):
        return obi_format_date((self._pointer)[0].header.creation_date)
    
    @staticmethod
    cdef type get_subclass_type(OBIDMS_column_p column_p) :
        
        cdef type                   subclass
        cdef OBIType_t              col_type

        col_type = column_p.header.returned_data_type         
        subclass = __OBIDMS_COLUMN_CLASS__[col_type]

        return subclass

    


######################################################################################################


cdef class OBIDMS_column_line :

    def __init__(self, OBIDMS_column column, index_t line_nb) :
        self._index = line_nb
        self._column = column
        self._column_pp = column._pointer
        self._column_p  = NULL
        self._len = self._column_pp[0].header.nb_elements_per_line

        if obi_column_prepare_to_get_value(self._column_pp[0],line_nb) < 0:
            raise IndexError("Cannot access to the line %d" % line_nb)
        
        
    def __contains__(self, str element_name):
        return (element_name in self._column.elements_names)

    def __repr__(self) :
        return str(self._column.get_line(self._index))
    
    cpdef update(self, data):
        if isinstance(data, dict):
            data=data.items()
        for key,value in data:
            if key in self:
                self[key]=value


######################################################################################################


cdef register_column_class(OBIType_t obitype,
                           type classe,
                           type python):
    """
    Each sub class of `OBIDMS_column` needs to be registered after its declaration
    to declare its relationship with an `OBIType_t`
    """
    global __OBIDMS_COLUMN_CLASS__

    assert issubclass(classe,Column)
    
    __OBIDMS_COLUMN_CLASS__[obitype]=(classe,python)
