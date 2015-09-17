#cython: language_level=3

from .capidmscolumn cimport *


cdef class OBIDMS_column:

    #Should only be initialized through a subclass
    def __init__(self, 
                 OBIDMS dms, 
                 column_name, 
                 bint create, 
                 bint clone, bint clone_data,
                 obiversion_t version_number, 
                 OBIType_t type,
                 size_t nb_lines, 
                 size_t nb_elements_per_line, 
                 str elements_names):
        self.dms = dms
        self.data_type = (name_data_type(type)).decode('UTF-8')
        self.column_name = column_name
        column_name_b = column_name.encode(encoding='UTF-8')
        dms_name_b = self.dms.dms_name.encode(encoding='UTF-8')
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
        elements_names = self.get_elements_names()
        if len(elements_names) > 1 :
            multiple_elements = True
        else :
            element_name = elements_names[0]
        lines_used = obi_column_get_nb_lines_used(self.pointer)
        for line_nb in xrange(lines_used):
            if multiple_elements :
                line = []
                for element_name in elements_names :
                    line.append(self.get_item(line_nb, element_name))
            else :
                line = self.get_item(line_nb, element_name)
            yield line

    def __setitem__(self, int line_nb, value):
        self.set_item(line_nb, "", value)
        
    def __getitem__(self, int line_nb):
        return self.get_item(line_nb, "")
    
    def get_elements_names(self):
        elements_names = obi_column_get_elements_names(self.pointer)
        return (elements_names.decode('UTF-8')).split(';')
             
    def get_data_type(self):
        return self.data_type
    
    def get_nb_lines_used(self):
        return obi_column_get_nb_lines_used(self.pointer)
        
   
        
        
        