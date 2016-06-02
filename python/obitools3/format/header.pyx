
cdef class HeaderFormat:
    
    def __init__(self, bint fastaHeader=True, list tags=[], bint printNAKeys=False):
        
        self.tags           = tags 
        self.printNaKeys    = printNAKeys
        
        if fastaHeader:
            self.start=">"
        else:
            self.start="@"
        
        self.headerBufferLength = 1000
        self.headerBuffer = []
        
    def __call__(self, dict data):
        cdef str header
        
        if data['definition'] is not None:
            header = "%s%s %s" % (self.start,data['id'],
                                  data['definition'])
        else:
            header = "%s%s" % (self.start,data['id'])
            
        return header
        
