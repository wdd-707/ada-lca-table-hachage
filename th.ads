with LCA;

-- Définition de structures de données associatives sous forme d'une table
-- de hachage (TH).  Chaque case de la table est une LCA qui contient les
-- couples dont les clés ont la même valeur de hachage (modulo Capacite).
generic
   type T_Cle is private;
   type T_Valeur is private;
   Capacite : Positive;   -- nombre de cases de la table
   with function Hachage (Cle : in T_Cle) return Integer;   -- fonction de hachage

package TH is

   type T_TH is limited private;

   -- Initialiser une Sda.  La Sda est vide.
   procedure Initialiser (Sda : out T_TH) with
      Post => Est_Vide (Sda);


   -- Détruire une Sda.  Elle ne devra plus être utilisée.
   procedure Detruire (Sda : in out T_TH);


   -- Est-ce qu'une Sda est vide ?
   function Est_Vide (Sda : in T_TH) return Boolean;


   -- Obtenir le nombre d'éléments d'une Sda.
   function Taille (Sda : in T_TH) return Integer with
      Post => Taille'Result >= 0
         and (Taille'Result = 0) = Est_Vide (Sda);


   -- Enregistrer une valeur associée à une Clé dans une Sda.
   -- Si la clé est déjà présente dans la Sda, sa valeur est changée.
   procedure Enregistrer (Sda : in out T_TH ; Cle : in T_Cle ; Valeur : in T_Valeur) with
      Post => Cle_Presente (Sda, Cle) and (La_Valeur (Sda, Cle) = Valeur)   -- valeur insérée
         and (not (Cle_Presente (Sda, Cle)'Old) or Taille (Sda) = Taille (Sda)'Old)
         and (Cle_Presente (Sda, Cle)'Old or Taille (Sda) = Taille (Sda)'Old + 1);


   -- Supprimer la valeur associée à une Clé dans une Sda.
   -- Exception : Cle_Absente_Error si Clé n'est pas utilisée dans la Sda
   procedure Supprimer (Sda : in out T_TH ; Cle : in T_Cle) with
      Post => Taille (Sda) = Taille (Sda)'Old - 1   -- un élément de moins
         and not Cle_Presente (Sda, Cle);            -- la clé a été supprimée


   -- Savoir si une Clé est présente dans une Sda.
   function Cle_Presente (Sda : in T_TH ; Cle : in T_Cle) return Boolean;


   -- Obtenir la valeur associée à une Cle dans la Sda.
   -- Exception : Cle_Absente_Error si Clé n'est pas utilisée dans la Sda
   function La_Valeur (Sda : in T_TH ; Cle : in T_Cle) return T_Valeur;


   -- Appliquer un traitement (Traiter) pour chaque couple d'une Sda.
   generic
      with procedure Traiter (Cle : in T_Cle ; Valeur : in T_Valeur);
   procedure Faire_Pour_Chaque (Sda : in T_TH);


   -- Afficher la Sda en révélant sa structure interne : une ligne par case,
   -- précédée de son indice.  Voici un exemple d'affichage.
   -- 0 -->["vingt-et-un" : 21]--E
   -- 1 --E
   generic
      with procedure Afficher_Cle (Cle : in T_Cle);
      with procedure Afficher_Donnee (Valeur : in T_Valeur);
   procedure Afficher_Debug (Sda : in T_TH);


private

   package LCA_TH is
      new LCA (T_Cle => T_Cle, T_Valeur => T_Valeur);

   type T_TH is array (0 .. Capacite - 1) of LCA_TH.T_LCA;

end TH;
