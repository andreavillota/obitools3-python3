###################
Pistes de reflexion
###################


******************************
Ce que l'on veut pouvoir faire
******************************

    * Gerer les valeurs manquantes
    * Modifier une colonne en cours d'ecriture (mmap)
    * Ajouter des valeurs a la fin du fichier d'une colonne en cours d'ecriture (mmap)
    

******
Divers
******

* Si l'ordre d'une colonne est change, elle est reecrite (pas d'index).
* Utilisation de semaphores pour la lecture
* Utilisation de tas pour l'indexation des chaines de caracteres. Chaque colonne dont 
  le type est OBIStr_t est stockee dans 3 fichiers : un fichier contenant les chaines, un 
  fichier contenant les index, et un fichier contenant le tas.
