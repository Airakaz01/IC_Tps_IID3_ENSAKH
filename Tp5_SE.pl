% =============================================
% Partie 1 : Base de connaissances statique
% =============================================

% Liste des symptômes possibles (pour référence)
% fievre, toux, mal_gorge, fatigue, courbatures, mal_tete, eternuements, nez_qui_coule

% Règles de diagnostic (statique pour patient fictif)
% On utilise le prédicat 'diagnostic_static' pour ne pas confondre avec la partie interactive
diagnostic_static(Patient, grippe) :- 
    symptome(Patient, fievre), 
    symptome(Patient, toux), 
    symptome(Patient, fatigue).

diagnostic_static(Patient, angine) :- 
    symptome(Patient, fievre), 
    symptome(Patient, mal_gorge).

% Faits pour tester la partie 1 (Patient p1)
symptome(p1, fievre).
symptome(p1, toux).
symptome(p1, fatigue).

% Test dans la console : ?- diagnostic_static(p1, M). -> M = grippe.

% =============================================
% Partie 2 & 3 : Système Interactif
% =============================================

% Déclaration dynamique pour pouvoir stocker les réponses de l'utilisateur en mémoire
:- dynamic reponse/2.

% --- Les Règles Médicales Interactives ---
% Ces règles utilisent 'a_symptome' qui va poser la question

maladie(grippe) :-
    a_symptome(fievre),
    a_symptome(toux),
    a_symptome(fatigue),
    a_symptome(courbatures).

maladie(angine) :-
    a_symptome(mal_gorge),
    a_symptome(fievre),
    \+ a_symptome(toux).  % \+ signifie NOT en Prolog (pas de toux généralement)

maladie(covid) :-
    a_symptome(fievre),
    a_symptome(toux),
    a_symptome(fatigue),
    a_symptome(perte_gout).

maladie(allergie) :-
    a_symptome(eternuements),
    a_symptome(nez_qui_coule),
    \+ a_symptome(fievre).

% --- Gestion des Questions (Mémorisation) ---

% 1. Si on connait déjà la réponse (oui), c'est vrai.
a_symptome(X) :-
    reponse(X, oui), !.

% 2. Si on connait déjà la réponse (non), c'est faux (fail).
a_symptome(X) :-
    reponse(X, non), !, fail.

% 3. Sinon, on pose la question.
a_symptome(X) :-
    poser_question(X).

poser_question(Symptome) :-
    format('Avez-vous le symptome suivant : ~w ? (o/n) ', [Symptome]),
    read(Reponse),
    (Reponse == 'o' -> 
        assert(reponse(Symptome, oui)), % On mémorise OUI
        true
    ; 
        assert(reponse(Symptome, non)), % On mémorise NON
        fail % On fait échouer le prédicat car le symptôme est absent
    ).

% --- Moteur Principal et Explication ---

expert :-
    % Nettoyage de la mémoire précédente
    retractall(reponse(_, _)),
    
    write('--- Bienvenue dans le système expert médical ---'), nl,
    write('Veuillez répondre par "o." ou "n." (avec le point).'), nl, nl,
    
    % On cherche une maladie qui correspond
    (maladie(M) ->
        nl,
        format('>>> DIAGNOSTIC : Vous pourriez avoir : ~w', [M]), nl,
        expliquer_pourquoi(M)
    ;
        nl, write('>>> Désolé, je ne trouve pas de maladie correspondant à vos symptômes.')
    ).

% Partie 3 : Explication
% On ré-affiche simplement les symptômes liés à la maladie trouvée qui sont VRAIS
expliquer_pourquoi(_) :-
    write('Car vous avez confirmé les symptômes suivants : '), nl,
    % On cherche toutes les réponses 'oui' stockées
    reponse(S, oui),
    format('- ~w', [S]), nl,
    fail. % Fail forcé pour faire du backtracking et afficher tous les symptômes
expliquer_pourquoi(_). % Finir avec succès quand il n'y a plus de symptômes