with Ada.Text_IO;            use Ada.Text_IO;
with Ada.Integer_Text_IO;    use Ada.Integer_Text_IO;
with Ada.Strings.Unbounded;  use Ada.Strings.Unbounded;
with SDA_Exceptions;         use SDA_Exceptions;
with LCA;

-- Scénario d'utilisation du module LCA : les clés sont des chaînes et les
-- valeurs des entiers.  Chaque opération est appelée puis vérifiée par des
-- pragma Assert (compiler avec -gnata).
procedure Scenario_LCA is

   package LCA_String_Integer is
      new LCA (T_Cle => Unbounded_String, T_Valeur => Integer);
   use LCA_String_Integer;

   -- Convertir une String en Unbounded_String (comme dans tester_lca.adb).
   function "+" (Item : in String) return Unbounded_String
      renames To_Unbounded_String;


   -- Afficher une clé entre guillemets.
   procedure Afficher_Cle (Cle : in Unbounded_String) is
   begin
      Put ("""" & To_String (Cle) & """");
   end Afficher_Cle;


   -- Afficher une valeur sans espace devant.
   procedure Afficher_Valeur (Valeur : in Integer) is
   begin
      Put (Valeur, 1);
   end Afficher_Valeur;


   procedure Afficher_LCA is
      new Afficher_Debug (Afficher_Cle => Afficher_Cle, Afficher_Donnee => Afficher_Valeur);


   Somme : Integer;   -- somme des valeurs calculée par Faire_Pour_Chaque


   -- Ajouter la valeur d'un couple à Somme.
   procedure Sommer (Cle : in Unbounded_String ; Valeur : in Integer) is
      pragma Unreferenced (Cle);
   begin
      Somme := Somme + Valeur;
   end Sommer;


   -- Ajouter la valeur d'un couple à Somme, sauf pour la clé "deux" sur
   -- laquelle le traitement échoue (levée d'une exception).
   procedure Sommer_Sauf_Deux (Cle : in Unbounded_String ; Valeur : in Integer) is
   begin
      if Cle = +"deux" then
         raise Constraint_Error;
      else
         Somme := Somme + Valeur;
      end if;
   end Sommer_Sauf_Deux;


   procedure Sommer_Tout is
      new Faire_Pour_Chaque (Traiter => Sommer);

   procedure Sommer_Tout_Sauf_Deux is
      new Faire_Pour_Chaque (Traiter => Sommer_Sauf_Deux);


   -- Vérifier que La_Valeur lève Cle_Absente_Error pour Cle.
   procedure Verifier_La_Valeur_Absente (Sda : in T_LCA ; Cle : in Unbounded_String) is
   begin
      Afficher_Valeur (La_Valeur (Sda, Cle));
      pragma Assert (False);   -- Cle_Absente_Error aurait dû être levée
   exception
      when Cle_Absente_Error =>
         null;
   end Verifier_La_Valeur_Absente;


   -- Vérifier que Supprimer_Iteratif lève Cle_Absente_Error pour Cle.
   procedure Verifier_Supprimer_Iteratif_Absente (Sda : in out T_LCA ; Cle : in Unbounded_String) is
   begin
      Supprimer_Iteratif (Sda, Cle);
      pragma Assert (False);   -- Cle_Absente_Error aurait dû être levée
   exception
      when Cle_Absente_Error =>
         null;
   end Verifier_Supprimer_Iteratif_Absente;


   -- Vérifier que Supprimer_Recursif lève Cle_Absente_Error pour Cle.
   procedure Verifier_Supprimer_Recursif_Absente (Sda : in out T_LCA ; Cle : in Unbounded_String) is
   begin
      Supprimer_Recursif (Sda, Cle);
      pragma Assert (False);   -- Cle_Absente_Error aurait dû être levée
   exception
      when Cle_Absente_Error =>
         null;
   end Verifier_Supprimer_Recursif_Absente;


   -- Vérifier que Supprimer lève Cle_Absente_Error pour Cle.
   procedure Verifier_Supprimer_Absente (Sda : in out T_LCA ; Cle : in Unbounded_String) is
   begin
      Supprimer (Sda, Cle);
      pragma Assert (False);   -- Cle_Absente_Error aurait dû être levée
   exception
      when Cle_Absente_Error =>
         null;
   end Verifier_Supprimer_Absente;


   Sda : T_LCA;   -- la LCA du scénario

begin
   Put_Line ("=== Scénario LCA ===");

   -- 1. Initialiser
   Initialiser (Sda);

   -- 2. Est_Vide
   pragma Assert (Est_Vide (Sda));

   -- 7. Taille (et 6. Cle_Presente) sur une LCA vide
   pragma Assert (Taille (Sda) = 0);
   pragma Assert (not Cle_Presente (Sda, +"un"));
   Put ("LCA vide           : ");
   Afficher_LCA (Sda);

   -- 5. et 8. La_Valeur et Supprimer sur une LCA vide
   Verifier_La_Valeur_Absente (Sda, +"un");
   Verifier_Supprimer_Iteratif_Absente (Sda, +"un");
   Verifier_Supprimer_Recursif_Absente (Sda, +"un");
   Verifier_Supprimer_Absente (Sda, +"un");
   pragma Assert (Est_Vide (Sda));

   -- 4. Enregistrer de nouvelles clés (les trois versions)
   Enregistrer_Iteratif (Sda, +"un", 1);
   pragma Assert (not Est_Vide (Sda));
   pragma Assert (Taille (Sda) = 1);
   pragma Assert (Cle_Presente (Sda, +"un"));
   pragma Assert (La_Valeur (Sda, +"un") = 1);

   Enregistrer_Recursif (Sda, +"deux", 2);
   pragma Assert (Taille (Sda) = 2);
   pragma Assert (Cle_Presente (Sda, +"deux"));
   pragma Assert (La_Valeur (Sda, +"deux") = 2);
   pragma Assert (La_Valeur (Sda, +"un") = 1);

   Enregistrer (Sda, +"trois", 3);
   pragma Assert (Taille (Sda) = 3);
   pragma Assert (Cle_Presente (Sda, +"trois"));
   pragma Assert (La_Valeur (Sda, +"trois") = 3);
   pragma Assert (not Cle_Presente (Sda, +"quatre"));
   Put ("Après insertions   : ");
   Afficher_LCA (Sda);   -- -->["un" : 1]-->["deux" : 2]-->["trois" : 3]--E

   -- 4. Enregistrer une clé déjà présente : la valeur est remplacée
   Enregistrer_Iteratif (Sda, +"deux", 22);
   pragma Assert (Taille (Sda) = 3);
   pragma Assert (La_Valeur (Sda, +"deux") = 22);

   Enregistrer_Recursif (Sda, +"trois", 33);
   pragma Assert (Taille (Sda) = 3);
   pragma Assert (La_Valeur (Sda, +"trois") = 33);

   Enregistrer (Sda, +"un", 11);
   pragma Assert (Taille (Sda) = 3);
   pragma Assert (La_Valeur (Sda, +"un") = 11);
   Put ("Après remplacements : ");
   Afficher_LCA (Sda);   -- -->["un" : 11]-->["deux" : 22]-->["trois" : 33]--E

   -- 5. La_Valeur d'une clé absente
   Verifier_La_Valeur_Absente (Sda, +"quatre");

   -- 9. Faire_Pour_Chaque
   Somme := 0;
   Sommer_Tout (Sda);
   pragma Assert (Somme = 11 + 22 + 33);

   -- 9. Faire_Pour_Chaque continue même si le traitement échoue sur "deux"
   Somme := 0;
   Sommer_Tout_Sauf_Deux (Sda);
   pragma Assert (Somme = 11 + 33);

   -- 8. Supprimer : en tête, en queue, au milieu (les trois versions)
   Enregistrer (Sda, +"quatre", 4);
   Enregistrer (Sda, +"cinq", 5);
   pragma Assert (Taille (Sda) = 5);

   Supprimer_Iteratif (Sda, +"un");   -- en tête
   pragma Assert (Taille (Sda) = 4);
   pragma Assert (not Cle_Presente (Sda, +"un"));
   pragma Assert (Cle_Presente (Sda, +"deux"));

   Supprimer_Recursif (Sda, +"cinq");   -- en queue
   pragma Assert (Taille (Sda) = 3);
   pragma Assert (not Cle_Presente (Sda, +"cinq"));
   pragma Assert (Cle_Presente (Sda, +"quatre"));

   Supprimer (Sda, +"trois");   -- au milieu
   pragma Assert (Taille (Sda) = 2);
   pragma Assert (not Cle_Presente (Sda, +"trois"));
   pragma Assert (La_Valeur (Sda, +"deux") = 22);
   pragma Assert (La_Valeur (Sda, +"quatre") = 4);

   -- 8. Supprimer une clé absente (dont une clé déjà supprimée)
   Verifier_Supprimer_Iteratif_Absente (Sda, +"un");
   Verifier_Supprimer_Recursif_Absente (Sda, +"cinq");
   Verifier_Supprimer_Absente (Sda, +"six");
   pragma Assert (Taille (Sda) = 2);

   -- 10. Afficher_Debug
   Put ("Après suppressions : ");
   Afficher_LCA (Sda);   -- -->["deux" : 22]-->["quatre" : 4]--E

   -- Supprimer les derniers éléments
   Supprimer_Recursif (Sda, +"deux");
   Supprimer_Iteratif (Sda, +"quatre");
   pragma Assert (Est_Vide (Sda));
   pragma Assert (Taille (Sda) = 0);

   -- 3. Detruire (après avoir remis des éléments)
   Enregistrer (Sda, +"un", 1);
   Enregistrer (Sda, +"deux", 2);
   Detruire (Sda);

   Put_Line ("Scénario LCA : OK");
end Scenario_LCA;
