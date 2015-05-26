from capidms cimport *

class OBIDMS:
    def __init__(self,name):
        self.pointer = obi_create_dms(name)
        
    def __del__(self):
        obi_close_dms(self.pointer)