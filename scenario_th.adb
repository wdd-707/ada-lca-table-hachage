with Ada.Text_IO;            use Ada.Text_IO;
with Ada.Integer_Text_IO;    use Ada.Integer_Text_IO;
with Ada.Strings.Unbounded;  use Ada.Strings.Unbounded;
with SDA_Exceptions;         use SDA_Exceptions;
with TH;

-- Scénario d'utilisation du module TH : table de 11 cases, clés chaînes,
-- valeurs entières, fonction de hachage = longueur de la clé.
-- Chaque opération est appelée puis vérifiée par des pragma Assert.
procedure Scenario_TH is

   -- Fonction de hachage : la longueur de la clé.
   function Longueur (Cle : in Unbounded_String) return Integer is
   begin
      return Length (Cle);
   end Longueur;


   package TH_String_Integer is
      new TH (T_Cle => Unbounded_String, T_Valeur => Integer,
              Capacite => 11, Hachage => Longueur);
   use TH_String_Integer;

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


   procedure Afficher_TH is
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
   procedure Verifier_La_Valeur_Absente (Sda : in T_TH ; Cle : in Unbounded_String) is
   begin
      Afficher_Valeur (La_Valeur (Sda, Cle));
      pragma Assert (False);   -- Cle_Absente_Error aurait dû être levée
   exception
      when Cle_Absente_Error =>
         null;
   end Verifier_La_Valeur_Absente;


   -- Vérifier que Supprimer lève Cle_Absente_Error pour Cle.
   procedure Verifier_Supprimer_Absente (Sda : in out T_TH ; Cle : in Unbounded_String) is
   begin
      Supprimer (Sda, Cle);
      pragma Assert (False);   -- Cle_Absente_Error aurait dû être levée
   exception
      when Cle_Absente_Error =>
         null;
   end Verifier_Supprimer_Absente;


   Sda : T_TH;   -- la table du scénario

begin
   Put_Line ("=== Scénario TH ===");

   -- 1. Initialiser
   Initialiser (Sda);

   -- 2. Est_Vide
   pragma Assert (Est_Vide (Sda));

   -- 7. Taille (et 6. Cle_Presente) sur une table vide
   pragma Assert (Taille (Sda) = 0);
   pragma Assert (not Cle_Presente (Sda, +"un"));

   -- 5. et 8. La_Valeur et Supprimer sur une table vide
   Verifier_La_Valeur_Absente (Sda, +"un");
   Verifier_Supprimer_Absente (Sda, +"un");
   pragma Assert (Est_Vide (Sda));

   -- 4. Enregistrer de nouvelles clés
   Enregistrer (Sda, +"un", 1);   -- case 2
   pragma Assert (not Est_Vide (Sda));
   pragma Assert (Taille (Sda) = 1);
   pragma Assert (Cle_Presente (Sda, +"un"));
   pragma Assert (La_Valeur (Sda, +"un") = 1);

   Enregistrer (Sda, +"deux", 2);   -- case 4
   Enregistrer (Sda, +"cinq", 5);   -- case 4 aussi : collision avec "deux"
   pragma Assert (Taille (Sda) = 3);
   pragma Assert (La_Valeur (Sda, +"deux") = 2);
   pragma Assert (La_Valeur (Sda, +"cinq") = 5);

   -- Clé plus longue que la capacité : 21 mod 11 = case 10
   Enregistrer (Sda, +"quatre-vingt-dix-neuf", 99);
   pragma Assert (Taille (Sda) = 4);
   pragma Assert (Cle_Presente (Sda, +"quatre-vingt-dix-neuf"));
   pragma Assert (La_Valeur (Sda, +"quatre-vingt-dix-neuf") = 99);

   -- Clé absente dont la case est occupée ("onze" est en case 4)
   pragma Assert (not Cle_Presente (Sda, +"onze"));
   Verifier_La_Valeur_Absente (Sda, +"onze");

   Put_Line ("Après insertions :");
   Afficher_TH (Sda);

   -- 4. Enregistrer une clé déjà présente : la valeur est remplacée
   Enregistrer (Sda, +"cinq", 55);
   pragma Assert (Taille (Sda) = 4);
   pragma Assert (La_Valeur (Sda, +"cinq") = 55);
   pragma Assert (La_Valeur (Sda, +"deux") = 2);

   -- 9. Faire_Pour_Chaque
   Somme := 0;
   Sommer_Tout (Sda);
   pragma Assert (Somme = 1 + 2 + 55 + 99);

   -- 9. Faire_Pour_Chaque continue même si le traitement échoue sur "deux"
   Somme := 0;
   Sommer_Tout_Sauf_Deux (Sda);
   pragma Assert (Somme = 1 + 55 + 99);

   -- 8. Supprimer : dans une case partagée puis dans une case seule
   Supprimer (Sda, +"deux");
   pragma Assert (Taille (Sda) = 3);
   pragma Assert (not Cle_Presente (Sda, +"deux"));
   pragma Assert (La_Valeur (Sda, +"cinq") = 55);

   Supprimer (Sda, +"un");
   pragma Assert (Taille (Sda) = 2);
   pragma Assert (not Cle_Presente (Sda, +"un"));

   -- 8. Supprimer une clé absente (dont une clé déjà supprimée)
   Verifier_Supprimer_Absente (Sda, +"deux");
   Verifier_Supprimer_Absente (Sda, +"onze");
   pragma Assert (Taille (Sda) = 2);

   -- 10. Afficher_Debug
   Put_Line ("Après suppressions :");
   Afficher_TH (Sda);

   -- Supprimer les derniers éléments
   Supprimer (Sda, +"cinq");
   Supprimer (Sda, +"quatre-vingt-dix-neuf");
   pragma Assert (Est_Vide (Sda));
   pragma Assert (Taille (Sda) = 0);

   -- 3. Detruire (après avoir remis des éléments)
   Enregistrer (Sda, +"un", 1);
   Enregistrer (Sda, +"deux", 2);
   Detruire (Sda);

   Put_Line ("Scénario TH : OK");
end Scenario_TH;
