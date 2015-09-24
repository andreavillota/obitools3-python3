#cython: language_level=3

cdef class OBIDMS_column:

    # Should only be initialized through a subclass
    def __init__(self, 
                 OBIDMS dms, 
                 object column_name,    # TODO
                 bint create, 
                 bint clone, bint clone_data,
                 obiversion_t version_number, 
                 OBIType_t type,
                 size_t nb_lines, 
                 size_t nb_elements_per_line, 
                 str elements_names):
        
        # Declarations
        cpdef bytes column_name_b
        cpdef bytes dms_name_b
        cpdef bytes elements_names_b
        
        # Fill structure
        self.dms = dms
        self.data_type = (name_data_type(type)).decode('UTF-8')
        self.column_name = column_name
        
        # Format the character strings to send them to C functions
        column_name_b = column_name.encode(encoding='UTF-8')
        dms_name_b = self.dms.dms_name.encode(encoding='UTF-8')
        
        # Create, clone or open column
        if create :
            if elements_names == None :  
                elements_names_b = column_name_b
            else :
                elements_names_b = elements_names.encode(encoding='UTF-8')
            self.pointer = obi_create_column(self.dms.pointer, column_name_b, type, nb_lines, nb_elements_per_line, elements_names_b)
        else :
            if clone :
                self.pointer = obi_clone_column(self.dms.pointer, column_name_b, version_number, clone_data)
            else :
                self.pointer = obi_open_column(self.dms.pointer, column_name_b, version_number)
    
    
    def __iter__(self):
    
        # Declarations
        cpdef list elements_names
        cpdef str element_name
        cpdef bint multiple_elements
        cpdef object line               # TODO
        cdef size_t lines_used
        cdef size_t line_nb
        
        # Check if there are multiple elements per line anf if yes, get their names
        elements_names = self.get_elements_names()
        if len(elements_names) > 1 :
            multiple_elements = True
        else :
            element_name = elements_names[0]
        
        # Yield each line
        lines_used = obi_column_get_nb_lines_used(self.pointer)
        for line_nb in xrange(lines_used):
            if multiple_elements :
                line = []
                for element_name in elements_names :
                    line.append(self.get_item(line_nb, element_name))
            else :
                line = self.get_item(line_nb, element_name)
            yield line


    def __setitem__(self, size_t line_nb, object value):
        self.set_item(line_nb, "", value)

        
    def __getitem__(self, size_t line_nb):
        return self.get_item(line_nb, "")

    cpdef object get_item(self, line_nb, element_name):
        raise NotImplementedError

    
    cpdef get_elements_names(self):
        cpdef bytes elements_names
        elements_names = obi_column_get_elements_names(self.pointer)
        return (elements_names.decode('UTF-8')).split(';')

             
    cpdef get_data_type(self):
        return self.data_type

    
    cpdef get_nb_lines_used(self):
        return obi_column_get_nb_lines_used(self.pointer)
        
   
