with Ada.Text_IO;            use Ada.Text_IO;
with SDA_Exceptions;         use SDA_Exceptions;
with Ada.Unchecked_Deallocation;

package body LCA is

   procedure Free is
      new Ada.Unchecked_Deallocation (Object => T_Cellule, Name => T_LCA);


   procedure Initialiser (Sda : out T_LCA) is
   begin
      Sda := null;
   end Initialiser;


   function Est_Vide (Sda : in T_LCA) return Boolean is
   begin
      return Sda = null;
   end Est_Vide;


   procedure Detruire (Sda : in out T_LCA) is
      A_Detruire : T_LCA;   -- cellule en cours de libération
   begin
      while Sda /= null loop
         A_Detruire := Sda;
         Sda := Sda.all.Suivant;
         Free (A_Detruire);
      end loop;
   end Detruire;


   function Taille (Sda : in T_LCA) return Integer is
      Curseur : T_LCA;     -- cellule courante
      Nombre  : Integer;   -- nombre de cellules déjà parcourues
   begin
      Curseur := Sda;
      Nombre := 0;
      while Curseur /= null loop
         Nombre := Nombre + 1;
         Curseur := Curseur.all.Suivant;
      end loop;
      return Nombre;
   end Taille;


   function Cle_Presente (Sda : in T_LCA ; Cle : in T_Cle) return Boolean is
      Curseur : T_LCA;   -- cellule courante
   begin
      Curseur := Sda;
      while Curseur /= null and then Curseur.all.Cle /= Cle loop
         Curseur := Curseur.all.Suivant;
      end loop;
      return Curseur /= null;
   end Cle_Presente;


   function La_Valeur (Sda : in T_LCA ; Cle : in T_Cle) return T_Valeur is
      Curseur : T_LCA;   -- cellule courante
   begin
      Curseur := Sda;
      while Curseur /= null and then Curseur.all.Cle /= Cle loop
         Curseur := Curseur.all.Suivant;
      end loop;

      if Curseur = null then
         raise Cle_Absente_Error;
      else
         return Curseur.all.Valeur;
      end if;
   end La_Valeur;


   procedure Enregistrer (Sda : in out T_LCA ; Cle : in T_Cle ; Valeur : in T_Valeur) is
   begin
      Enregistrer_Iteratif (Sda, Cle, Valeur);
   end Enregistrer;


   procedure Enregistrer_Iteratif (Sda : in out T_LCA ; Cle : in T_Cle ; Valeur : in T_Valeur) is
      Curseur : T_LCA;   -- cellule courante
   begin
      if Sda = null then
         Sda := new T_Cellule'(Cle => Cle, Valeur => Valeur, Suivant => null);
      else
         -- Avancer jusqu'à la cellule de Cle ou, à défaut, jusqu'à la dernière.
         Curseur := Sda;
         while Curseur.all.Suivant /= null and then Curseur.all.Cle /= Cle loop
            Curseur := Curseur.all.Suivant;
         end loop;

         if Curseur.all.Cle = Cle then
            Curseur.all.Valeur := Valeur;
         else
            Curseur.all.Suivant := new T_Cellule'(Cle => Cle, Valeur => Valeur, Suivant => null);
         end if;
      end if;
   end Enregistrer_Iteratif;


   procedure Enregistrer_Recursif (Sda : in out T_LCA ; Cle : in T_Cle ; Valeur : in T_Valeur) is
   begin
      if Sda = null then
         Sda := new T_Cellule'(Cle => Cle, Valeur => Valeur, Suivant => null);
      elsif Sda.all.Cle = Cle then
         Sda.all.Valeur := Valeur;
      else
         Enregistrer_Recursif (Sda.all.Suivant, Cle, Valeur);
      end if;
   end Enregistrer_Recursif;


   procedure Supprimer (Sda : in out T_LCA ; Cle : in T_Cle) is
   begin
      Supprimer_Iteratif (Sda, Cle);
   end Supprimer;


   procedure Supprimer_Iteratif (Sda : in out T_LCA ; Cle : in T_Cle) is
      Precedent  : T_LCA;   -- cellule qui précède la cellule à supprimer
      A_Detruire : T_LCA;   -- cellule à supprimer
   begin
      if Sda = null then
         raise Cle_Absente_Error;
      elsif Sda.all.Cle = Cle then
         -- La cellule à supprimer est la première.
         A_Detruire := Sda;
         Sda := Sda.all.Suivant;
         Free (A_Detruire);
      else
         -- Chercher la cellule qui précède celle de Cle.
         Precedent := Sda;
         while Precedent.all.Suivant /= null and then Precedent.all.Suivant.all.Cle /= Cle loop
            Precedent := Precedent.all.Suivant;
         end loop;

         if Precedent.all.Suivant = null then
            raise Cle_Absente_Error;
         else
            A_Detruire := Precedent.all.Suivant;
            Precedent.all.Suivant := A_Detruire.all.Suivant;
            Free (A_Detruire);
         end if;
      end if;
   end Supprimer_Iteratif;


   procedure Supprimer_Recursif (Sda : in out T_LCA ; Cle : in T_Cle) is
      A_Detruire : T_LCA;   -- cellule à supprimer
   begin
      if Sda = null then
         raise Cle_Absente_Error;
      elsif Sda.all.Cle = Cle then
         A_Detruire := Sda;
         Sda := Sda.all.Suivant;
         Free (A_Detruire);
      else
         Supprimer_Recursif (Sda.all.Suivant, Cle);
      end if;
   end Supprimer_Recursif;


   procedure Faire_Pour_Chaque (Sda : in T_LCA) is

      -- Appliquer Traiter sur un couple en ignorant son éventuel échec
      -- pour pouvoir continuer sur les couples suivants.
      procedure Traiter_Protege (Cle : in T_Cle ; Valeur : in T_Valeur) is
      begin
         Traiter (Cle, Valeur);
      exception
         when others =>
            null;
      end Traiter_Protege;

      Curseur : T_LCA;   -- cellule courante
   begin
      Curseur := Sda;
      while Curseur /= null loop
         Traiter_Protege (Curseur.all.Cle, Curseur.all.Valeur);
         Curseur := Curseur.all.Suivant;
      end loop;
   end Faire_Pour_Chaque;


   procedure Afficher_Debug (Sda : in T_LCA) is
      Curseur : T_LCA;   -- cellule courante
   begin
      Curseur := Sda;
      while Curseur /= null loop
         Put ("-->[");
         Afficher_Cle (Curseur.all.Cle);
         Put (" : ");
         Afficher_Donnee (Curseur.all.Valeur);
         Put ("]");
         Curseur := Curseur.all.Suivant;
      end loop;
      Put_Line ("--E");
   end Afficher_Debug;

end LCA;
