with Ada.Text_IO;            use Ada.Text_IO;
with Ada.Integer_Text_IO;    use Ada.Integer_Text_IO;

package body TH is

   -- Obtenir l'indice de la case associée à une clé.
   function Indice (Cle : in T_Cle) return Integer is
   begin
      return Hachage (Cle) mod Capacite;
   end Indice;


   procedure Initialiser (Sda : out T_TH) is
   begin
      for I in Sda'Range loop
         LCA_TH.Initialiser (Sda (I));
      end loop;
   end Initialiser;


   procedure Detruire (Sda : in out T_TH) is
   begin
      for I in Sda'Range loop
         LCA_TH.Detruire (Sda (I));
      end loop;
   end Detruire;


   function Est_Vide (Sda : in T_TH) return Boolean is
      I : Integer;   -- indice de la case courante
   begin
      I := Sda'First;
      while I <= Sda'Last and then LCA_TH.Est_Vide (Sda (I)) loop
         I := I + 1;
      end loop;
      return I > Sda'Last;
   end Est_Vide;


   function Taille (Sda : in T_TH) return Integer is
      Nombre : Integer;   -- nombre d'éléments des cases déjà parcourues
   begin
      Nombre := 0;
      for I in Sda'Range loop
         Nombre := Nombre + LCA_TH.Taille (Sda (I));
      end loop;
      return Nombre;
   end Taille;


   procedure Enregistrer (Sda : in out T_TH ; Cle : in T_Cle ; Valeur : in T_Valeur) is
   begin
      LCA_TH.Enregistrer (Sda (Indice (Cle)), Cle, Valeur);
   end Enregistrer;


   procedure Supprimer (Sda : in out T_TH ; Cle : in T_Cle) is
   begin
      LCA_TH.Supprimer (Sda (Indice (Cle)), Cle);
   end Supprimer;


   function Cle_Presente (Sda : in T_TH ; Cle : in T_Cle) return Boolean is
   begin
      return LCA_TH.Cle_Presente (Sda (Indice (Cle)), Cle);
   end Cle_Presente;


   function La_Valeur (Sda : in T_TH ; Cle : in T_Cle) return T_Valeur is
   begin
      return LCA_TH.La_Valeur (Sda (Indice (Cle)), Cle);
   end La_Valeur;


   procedure Faire_Pour_Chaque (Sda : in T_TH) is
      procedure Faire_Pour_Chaque_LCA is
         new LCA_TH.Faire_Pour_Chaque (Traiter => Traiter);
   begin
      for I in Sda'Range loop
         Faire_Pour_Chaque_LCA (Sda (I));
      end loop;
   end Faire_Pour_Chaque;


   procedure Afficher_Debug (Sda : in T_TH) is
      procedure Afficher_Debug_LCA is
         new LCA_TH.Afficher_Debug (Afficher_Cle => Afficher_Cle, Afficher_Donnee => Afficher_Donnee);
   begin
      for I in Sda'Range loop
         Put (I, 1);
         Put (" ");
         Afficher_Debug_LCA (Sda (I));
      end loop;
   end Afficher_Debug;

end TH;
