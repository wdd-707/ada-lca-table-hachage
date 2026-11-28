with Ada.Text_IO;            use Ada.Text_IO;
with SDA_Exceptions;         use SDA_Exceptions;
with Ada.Strings.Unbounded;  use Ada.Strings.Unbounded;
with TH;

-- Programme de test du module TH, construit sur le modèle de tester_lca.adb.
-- Les tests sont lancés sur deux tables :
--   * clés chaînes, hachage = longueur, 11 cases ("deux" et "cinq" en collision) ;
--   * clés entières, hachage = identité, 3 cases (toutes les clés en collision).
procedure Tester_TH is

   generic
      type K is private;   -- le type des clés
      type V is private;   -- le type des valeurs
      K1, K2, K3, K4, K5 : K;   -- 5 clés différentes
      V1, V2, V3, V4 : V;       -- 4 valeurs différentes
      Capacite_Test : Positive;   -- nombre de cases de la table
      with function Hachage_Test (Cle : in K) return Integer;
   package Testeur is

      -- Vérifier que les clés sont différentes
      pragma Assert (K1 /= K2 and K1 /= K3 and K1 /= K4 and K1 /= K5
         and K2 /= K3 and K2 /= K4 and K2 /= K5
         and K3 /= K4 and K3 /= K5
         and K4 /= K5);

      -- Vérifier que les valeurs sont différentes
      pragma Assert (V1 /= V2 and V1 /= V3 and V1 /= V4
         and V2 /= V3 and V2 /= V4
         and V3 /= V4);

      -- Lancer tous les tests.
      generic
         with function "+" (Gauche, Droite : in V) return V;
      procedure Tester_Tout;

      -- Tester Initialiser, Est_Vide, Taille et Detruire (partiel).
      procedure Tester_Initialiser;

      -- Tester l'opération Enregistrer.
      procedure Tester_Enregistrer;

      -- Tester l'opération La_Valeur.
      procedure Tester_La_Valeur;

      -- Tester Supprimer.
      procedure Tester_Supprimer;

      -- Tester Faire_Pour_Chaque.
      generic
         with function "+" (Gauche, Droite : in V) return V;
      procedure Tester_Faire_Pour_Chaque;

   end Testeur;


   package body Testeur is

      package P_TH is
         new TH (T_Cle => K, T_Valeur => V,
                 Capacite => Capacite_Test, Hachage => Hachage_Test);
      use P_TH;


      procedure Tester_Tout is
         procedure Tester_Faire_Pour_Chaque_Instancie is
            new Tester_Faire_Pour_Chaque ("+");
      begin
         Tester_Initialiser;
         Tester_Enregistrer;
         Tester_La_Valeur;
         Tester_Supprimer;
         Tester_Faire_Pour_Chaque_Instancie;

         Put_Line ("Tests : OK.");
      end Tester_Tout;


      -- Initialiser une TH avec (K1, V1), etc. en vérifiant l'état
      -- de la TH à chaque étape.
      procedure Creer_TH (Sda : out T_TH) is
      begin
         Initialiser (Sda);
         pragma Assert (Est_Vide (Sda));
         pragma Assert (Taille (Sda) = 0);
         pragma Assert (not Cle_Presente (Sda, K1));
         pragma Assert (not Cle_Presente (Sda, K2));
         pragma Assert (not Cle_Presente (Sda, K3));
         pragma Assert (not Cle_Presente (Sda, K4));

         Enregistrer (Sda, K1, V1);
         pragma Assert (not Est_Vide (Sda));
         pragma Assert (Taille (Sda) = 1);
         pragma Assert (Cle_Presente (Sda, K1));
         pragma Assert (not Cle_Presente (Sda, K2));
         pragma Assert (not Cle_Presente (Sda, K3));
         pragma Assert (not Cle_Presente (Sda, K4));
         pragma Assert (La_Valeur (Sda, K1) = V1);

         Enregistrer (Sda, K2, V2);
         pragma Assert (not Est_Vide (Sda));
         pragma Assert (Taille (Sda) = 2);
         pragma Assert (Cle_Presente (Sda, K1));
         pragma Assert (Cle_Presente (Sda, K2));
         pragma Assert (not Cle_Presente (Sda, K3));
         pragma Assert (not Cle_Presente (Sda, K4));
         pragma Assert (La_Valeur (Sda, K1) = V1);
         pragma Assert (La_Valeur (Sda, K2) = V2);

         Enregistrer (Sda, K3, V3);
         pragma Assert (not Est_Vide (Sda));
         pragma Assert (Taille (Sda) = 3);
         pragma Assert (Cle_Presente (Sda, K1));
         pragma Assert (Cle_Presente (Sda, K2));
         pragma Assert (Cle_Presente (Sda, K3));
         pragma Assert (not Cle_Presente (Sda, K4));
         pragma Assert (La_Valeur (Sda, K1) = V1);
         pragma Assert (La_Valeur (Sda, K2) = V2);
         pragma Assert (La_Valeur (Sda, K3) = V3);

         Enregistrer (Sda, K4, V4);
         pragma Assert (not Est_Vide (Sda));
         pragma Assert (Taille (Sda) = 4);
         pragma Assert (Cle_Presente (Sda, K1));
         pragma Assert (Cle_Presente (Sda, K2));
         pragma Assert (Cle_Presente (Sda, K3));
         pragma Assert (Cle_Presente (Sda, K4));
         pragma Assert (La_Valeur (Sda, K1) = V1);
         pragma Assert (La_Valeur (Sda, K2) = V2);
         pragma Assert (La_Valeur (Sda, K3) = V3);
         pragma Assert (La_Valeur (Sda, K4) = V4);
      end Creer_TH;


      procedure Tester_Initialiser is
         Sda : T_TH;
      begin
         Put ("Tester_Initialiser : ");
         Initialiser (Sda);
         pragma Assert (Est_Vide (Sda));
         pragma Assert (Taille (Sda) = 0);
         Detruire (Sda);
         Put_Line ("OK");
      end Tester_Initialiser;


      procedure Tester_Enregistrer is
         Sda : T_TH;
      begin
         Put ("Tester_Enregistrer : ");

         -- Tester l'ajout d'éléments non déjà présents
         Creer_TH (Sda);

         -- Tester l'ajout d'un élément présent => remplacement
         Enregistrer (Sda, K1, V4);
         pragma Assert (Taille (Sda) = 4);
         pragma Assert (La_Valeur (Sda, K1) = V4);
         pragma Assert (La_Valeur (Sda, K2) = V2);
         pragma Assert (La_Valeur (Sda, K3) = V3);
         pragma Assert (La_Valeur (Sda, K4) = V4);

         Enregistrer (Sda, K2, V1);
         pragma Assert (Taille (Sda) = 4);
         pragma Assert (La_Valeur (Sda, K1) = V4);
         pragma Assert (La_Valeur (Sda, K2) = V1);
         pragma Assert (La_Valeur (Sda, K3) = V3);
         pragma Assert (La_Valeur (Sda, K4) = V4);

         Enregistrer (Sda, K4, V2);
         pragma Assert (Taille (Sda) = 4);
         pragma Assert (La_Valeur (Sda, K1) = V4);
         pragma Assert (La_Valeur (Sda, K2) = V1);
         pragma Assert (La_Valeur (Sda, K3) = V3);
         pragma Assert (La_Valeur (Sda, K4) = V2);

         Enregistrer (Sda, K3, V2);
         pragma Assert (Taille (Sda) = 4);
         pragma Assert (La_Valeur (Sda, K1) = V4);
         pragma Assert (La_Valeur (Sda, K2) = V1);
         pragma Assert (La_Valeur (Sda, K3) = V2);
         pragma Assert (La_Valeur (Sda, K4) = V2);

         Detruire (Sda);

         Put_Line ("OK");
      end Tester_Enregistrer;


      procedure Tester_La_Valeur is

         -- Vérifier que l'exception Cle_Absente_Error se produit.
         procedure Verifier_Avec_Cle_Absente (Sda : in T_TH ; Cle : in K) is
            Valeur : V;
         begin
            pragma Unreferenced (Valeur);
            Valeur := La_Valeur (Sda, Cle);
            pragma Assert (False);   -- pas de Cle_Absente_Error
         exception
            when Cle_Absente_Error =>
               null;
         end Verifier_Avec_Cle_Absente;

         Sda : T_TH;
      begin
         Put ("Tester_La_Valeur : ");

         -- Tester des clés absentes
         Initialiser (Sda);
         Verifier_Avec_Cle_Absente (Sda, K1);
         Detruire (Sda);

         Creer_TH (Sda);
         Verifier_Avec_Cle_Absente (Sda, K5);

         -- Tester des clés présentes
         pragma Assert (La_Valeur (Sda, K1) = V1);
         pragma Assert (La_Valeur (Sda, K2) = V2);
         pragma Assert (La_Valeur (Sda, K3) = V3);
         pragma Assert (La_Valeur (Sda, K4) = V4);
         Detruire (Sda);

         Put_Line ("OK");
      end Tester_La_Valeur;


      procedure Tester_Supprimer_Element_Absent is

         -- Vérifier que Supprimer lève Cle_Absente_Error.
         procedure Verifier_Supprimer_Absent (Sda : in out T_TH ; Cle : in K) is
         begin
            Supprimer (Sda, Cle);
            pragma Assert (False);   -- une exception aurait dû se produire
         exception
            when Cle_Absente_Error =>
               null;
         end Verifier_Supprimer_Absent;

         Sda : T_TH;
      begin
         Put ("Tester_Supprimer_Element_Absent : ");

         Initialiser (Sda);
         Verifier_Supprimer_Absent (Sda, K5);
         Verifier_Supprimer_Absent (Sda, K2);
         Detruire (Sda);

         Initialiser (Sda);
         Enregistrer (Sda, K1, V1);
         Verifier_Supprimer_Absent (Sda, K5);
         Verifier_Supprimer_Absent (Sda, K2);
         Verifier_Supprimer_Absent (Sda, K4);
         pragma Assert (Taille (Sda) = 1);

         Enregistrer (Sda, K3, V3);
         Verifier_Supprimer_Absent (Sda, K5);
         Verifier_Supprimer_Absent (Sda, K2);
         Verifier_Supprimer_Absent (Sda, K4);
         pragma Assert (Taille (Sda) = 2);
         Detruire (Sda);

         Creer_TH (Sda);
         Verifier_Supprimer_Absent (Sda, K5);
         pragma Assert (Taille (Sda) = 4);
         Detruire (Sda);

         Put_Line ("OK");
      end Tester_Supprimer_Element_Absent;


      procedure Tester_Supprimer_Element_Existant is
         Sda : T_TH;
      begin
         Put ("Tester_Supprimer_Element_Existant : ");

         -- Supprimer le dernier ajouté
         Creer_TH (Sda);
         Supprimer (Sda, K4);
         pragma Assert (Taille (Sda) = 3);
         pragma Assert (Cle_Presente (Sda, K1));
         pragma Assert (Cle_Presente (Sda, K2));
         pragma Assert (Cle_Presente (Sda, K3));
         pragma Assert (not Cle_Presente (Sda, K4));
         Detruire (Sda);

         -- Supprimer le premier ajouté
         Creer_TH (Sda);
         Supprimer (Sda, K1);
         pragma Assert (Taille (Sda) = 3);
         pragma Assert (not Cle_Presente (Sda, K1));
         pragma Assert (Cle_Presente (Sda, K2));
         pragma Assert (Cle_Presente (Sda, K3));
         pragma Assert (Cle_Presente (Sda, K4));
         Detruire (Sda);

         -- Supprimer le deuxième ajouté
         Creer_TH (Sda);
         Supprimer (Sda, K2);
         pragma Assert (Taille (Sda) = 3);
         pragma Assert (Cle_Presente (Sda, K1));
         pragma Assert (not Cle_Presente (Sda, K2));
         pragma Assert (Cle_Presente (Sda, K3));
         pragma Assert (Cle_Presente (Sda, K4));
         Detruire (Sda);

         -- Supprimer le troisième ajouté
         Creer_TH (Sda);
         Supprimer (Sda, K3);
         pragma Assert (Taille (Sda) = 3);
         pragma Assert (Cle_Presente (Sda, K1));
         pragma Assert (Cle_Presente (Sda, K2));
         pragma Assert (not Cle_Presente (Sda, K3));
         pragma Assert (Cle_Presente (Sda, K4));
         Detruire (Sda);

         -- Tout supprimer
         Creer_TH (Sda);
         Supprimer (Sda, K2);
         Supprimer (Sda, K4);
         Supprimer (Sda, K1);
         Supprimer (Sda, K3);
         pragma Assert (Est_Vide (Sda));
         pragma Assert (Taille (Sda) = 0);
         Detruire (Sda);

         Put_Line ("OK");
      end Tester_Supprimer_Element_Existant;


      procedure Tester_Supprimer is
      begin
         Tester_Supprimer_Element_Absent;
         Tester_Supprimer_Element_Existant;
         Put_Line ("Tester_Supprimer : OK");
      end Tester_Supprimer;


      procedure Tester_Faire_Pour_Chaque is

         Somme : V;   -- variable utilisée pour Sommer ou Sommer_Sauf

         procedure Sommer (Cle : in K ; Valeur : in V) is
            pragma Unreferenced (Cle);
         begin
            Somme := Somme + Valeur;
         end Sommer;

         Exception_Locale : exception;

         Sauf : V;   -- utilisé par Sommer_Sauf

         procedure Sommer_Sauf (Cle : in K ; Valeur : in V) is
            pragma Unreferenced (Cle);
         begin
            if Valeur = Sauf then
               raise Exception_Locale;
            else
               Somme := Somme + Valeur;
            end if;
         end Sommer_Sauf;

         procedure Sommer is
            new Faire_Pour_Chaque (Sommer);
         procedure Sommer_Sauf is
            new Faire_Pour_Chaque (Sommer_Sauf);

         Sda : T_TH;
      begin
         Put ("Tester_Faire_Pour_Chaque : ");

         -- Faire la somme des éléments d'une TH
         Creer_TH (Sda);
         Somme := V1;   -- On ne connait pas l'élément neutre de V
         Sommer (Sda);
         pragma Assert (Somme = V1 + V1 + V2 + V3 + V4);

         Somme := V1;
         Sauf := V1;
         Sommer_Sauf (Sda);
         pragma Assert (Somme = V1 + V2 + V3 + V4);

         Somme := V1;
         Sauf := V2;
         Sommer_Sauf (Sda);
         pragma Assert (Somme = V1 + V1 + V3 + V4);

         Somme := V1;
         Sauf := V4;
         Sommer_Sauf (Sda);
         pragma Assert (Somme = V1 + V1 + V2 + V3);

         Somme := V1;
         Sauf := V1;
         Enregistrer (Sda, K4, V1);
         Sommer_Sauf (Sda);
         pragma Assert (Somme = V1 + V2 + V3);

         Somme := V1;
         Enregistrer (Sda, K3, V1);
         Sommer_Sauf (Sda);
         pragma Assert (Somme = V1 + V2);

         Somme := V1;
         Enregistrer (Sda, K2, V1);
         Sommer_Sauf (Sda);
         pragma Assert (Somme = V1);

         Detruire (Sda);
         Put_Line ("OK");
      exception
         when Exception_Locale =>
            Put_Line ("Relire les explications sur l'opération 9 d'une SDA.");
            pragma Assert (False);
      end Tester_Faire_Pour_Chaque;

   end Testeur;


   -- Fonction de hachage : la longueur de la clé.
   function Longueur (Cle : in Unbounded_String) return Integer is
   begin
      return Length (Cle);
   end Longueur;


   -- Fonction de hachage : l'identité.
   function Identite (Cle : in Integer) return Integer is
   begin
      return Cle;
   end Identite;


   -- Surcharge l'opérateur unaire "+" pour convertir une String
   -- en Unbounded_String.
   function "+" (Item : in String) return Unbounded_String
      renames To_Unbounded_String;


   -- Clés chaînes, 11 cases : "deux" et "cinq" (longueur 4) sont en collision.
   package Testeur_String_Integer is
      new Testeur (K => Unbounded_String, V => Integer,
                   K1 => +"un", K2 => +"deux", K3 => +"trois", K4 => +"cinq", K5 => +"six",
                   V1 => 1, V2 => 2, V3 => 3, V4 => 4,
                   Capacite_Test => 11, Hachage_Test => Longueur);

   procedure Tester_Tout_String_Integer is
      new Testeur_String_Integer.Tester_Tout ("+");


   -- Clés entières, 3 cases : 1, 4, 7, 10 et 13 sont toutes dans la case 1.
   package Testeur_Integer_Integer is
      new Testeur (K => Integer, V => Integer,
                   K1 => 1, K2 => 4, K3 => 7, K4 => 10, K5 => 13,
                   V1 => 1, V2 => 2, V3 => 3, V4 => 4,
                   Capacite_Test => 3, Hachage_Test => Identite);

   procedure Tester_Tout_Integer_Integer is
      new Testeur_Integer_Integer.Tester_Tout ("+");

begin
   Put_Line ("--- TH : clés chaînes, 11 cases ---");
   Tester_Tout_String_Integer;
   New_Line;

   Put_Line ("--- TH : clés entières, 3 cases ---");
   Tester_Tout_Integer_Integer;
   New_Line;

   Put_Line ("Tous les tests ont réussi.");
end Tester_TH;
