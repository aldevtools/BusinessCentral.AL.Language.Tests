// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlelement/xmlelement-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (a standalone app first, then this file).
// Facts (the three BC versions gave the same value for every cell; 339 cells, each run as Create(Name, Node, ...) and, where the runner serves it, as Create(Name) then Add(Node, ...)):
// 1. XmlElement.Create(Name, Node, ...) is Create(Name) followed by Add(Node, ...): the node as the second argument is content, not a namespace. The two forms gave the same
//    value in every cell, for an XmlText, XmlElement, XmlComment, XmlCData, XmlProcessingInstruction or XmlAttribute variable, and for an XmlNode variable that holds one of them
//    (cells X.N*); a node that was never attached, attached in another tree, attached then removed, or the root of a document (a node with a parent is copied, the others are
//    taken over: the variable points into the new element); the same variable two or three times; nothing, an empty string, a text, an element or a text node after it
//    (a text after a text node is appended to that node); a node as third or fourth argument; an attribute twice raises InvalidOperation.
// 2. An XmlNodeList as content (cells L.*, S.L*, Y.*): the content is the WriteTo text of each member, joined, added as one text (so it is escaped when the element is written);
//    an empty list adds nothing and no end-tag mark; a list with an empty XmlText member adds an empty string (the element is written <n></n>, IsEmpty No);
//    special characters in a member are escaped by its WriteTo and again by the element (Y.Lesc*).
// 3. Create('n', 'x', List) takes the text as the namespace (<n xmlns="x">), and Create('n', '', List) as no namespace; these two are not cells of this file.
// CLAIM: In the 339 cells measured here, XmlElement.Create(Name, Node, ...) gives the same element as Create(Name) followed by Add(Node, ...) for an XmlText, XmlElement, XmlComment, XmlCData, XmlProcessingInstruction, XmlAttribute or XmlNode variable, and an XmlNodeList as content is added as the joined WriteTo text of its members.
// Not measured: a namespace as the second argument followed by a node (cells ns.* are in XmlEmptyStringAttrCreate.al), other XmlNode kinds (XmlDocument, XmlDeclaration, XmlDocumentType) as content, and element values beyond the cells listed above.
// BC versions: 27, 28, 29
//
// Cell: <variable kind><state>.<what follows> (S.*, second argument), B.* third argument, T.* two trees, C.* three or more arguments, L.* and Y.* lists, X.* more kinds.
// Variables: E element, T text, M comment, D CDATA, I processing instruction, A attribute, N XmlNode, L XmlNodeList. States: N never attached, A attached in a tree Q, R attached then removed,
// D root of a document. A value is <result>|<child count>/<child node types E T D C P>/<IsEmpty>/<WriteTo of the element>, then T variable values (T1=), the list (LW=: WriteTo of each member),
// mut= (the element after the variables given were changed: a copy keeps the old value), Q= (the other tree) and Doc= (the document).

codeunit 72401 "LT Xml CreateVsAdd Cells"
{
    var
        P: XmlElement;
        Q: XmlElement;
        Doc: XmlDocument;
        HasP: Boolean;
        E1: XmlElement;
        E2: XmlElement;
        E3: XmlElement;
        E4: XmlElement;
        T1: XmlText;
        T2: XmlText;
        T3: XmlText;
        M1: XmlComment;
        M2: XmlComment;
        D1: XmlCData;
        D2: XmlCData;
        I1: XmlProcessingInstruction;
        I2: XmlProcessingInstruction;
        A1: XmlAttribute;
        A2: XmlAttribute;
        A3: XmlAttribute;
        N1: XmlNode;
        L1: XmlNodeList;

    local procedure Reset()
    begin
        HasP := false;
        Q := XmlElement.Create('q');
    end;

    local procedure Snap(El: XmlElement): Text
    var
        T: Text;
        N: XmlNode;
        Types: Text;
    begin
        El.WriteTo(T);
        foreach N in El.GetChildNodes() do
            if N.IsXmlElement() then
                Types += 'E'
            else
                if N.IsXmlText() then
                    Types += 'T'
                else
                    if N.IsXmlCData() then
                        Types += 'D'
                    else
                        if N.IsXmlComment() then
                            Types += 'C'
                        else
                            if N.IsXmlProcessingInstruction() then
                                Types += 'P'
                            else
                                Types += '?';
        exit(Format(El.GetChildNodes().Count()) + '/' + Types + '/' + Format(El.IsEmpty()) + '/' + T);
    end;

    local procedure WriteOf(N: XmlNode): Text
    var
        T: Text;
    begin
        N.WriteTo(T);
        exit(T);
    end;

    local procedure ListW(L: XmlNodeList): Text
    var
        N: XmlNode;
        R: Text;
    begin
        foreach N in L do
            R += '[' + Written(N) + ']';
        exit(R);
    end;

    local procedure Written(N: XmlNode) T: Text
    begin
        if not TryW(N, T) then
            T := '<ERR>';
    end;

    [TryFunction]
    local procedure TryW(N: XmlNode; var T: Text)
    begin
        N.WriteTo(T);
    end;

    local procedure TextOf(Name: Text): Text
    begin
        case Name of
            'T1':
                exit(T1.Value);
            'T2':
                exit(T2.Value);
            'T3':
                exit(T3.Value);
        end;
    end;

    local procedure Mutate(Name: Text)
    begin
        case Name of
            'E1':
                E1.SetAttribute('m', '1');
            'E2':
                E2.SetAttribute('m', '1');
            'E3':
                E3.SetAttribute('m', '1');
            'E4':
                E4.SetAttribute('m', '1');
            'T1':
                T1.Value('MUT');
            'T2':
                T2.Value('MUT');
            'T3':
                T3.Value('MUT');
            'M1':
                M1.Value('MUT');
            'M2':
                M2.Value('MUT');
            'D1':
                D1.Value('MUT');
            'D2':
                D2.Value('MUT');
            'I1':
                I1.SetData('MUT');
            'I2':
                I2.SetData('MUT');
            'A1':
                A1.Value('MUT');
            'A2':
                A2.Value('MUT');
            'A3':
                A3.Value('MUT');
        end;
    end;

    // The value of one cell: what the call gave (result or error), the element, the text variables, the lists, the element after
    // the variables it was given changed (mut=, a node is copied or taken over), the second tree Q and the document Doc.
    local procedure Finish(Ok: Boolean; Used: Text): Text
    var
        Ret: Text;
        Name: Text;
        Mut: Boolean;
    begin
        Ret := 'ok';
        if not Ok then
            Ret := 'ERR ' + GetLastErrorText();
        Ret += '|';
        if HasP and (Ret = 'ok|') then
            Ret += Snap(P);
        foreach Name in Used.Split(',') do begin
            if Name.StartsWith('T') then
                Ret += '|' + Name + '=' + TextOf(Name);
            if Name = 'L1' then
                Ret += '|LW=' + ListW(L1);
        end;
        foreach Name in Used.Split(',') do
            Mutate(Name);
        if HasP and Ret.StartsWith('ok|') then
            Ret += '|mut=' + Snap(P);
        if Used.Contains(',Q,') then
            Ret += '|Q=' + WriteOf(Q.AsXmlNode());
        if Used.Contains(',Doc,') then
            Ret += '|Doc=' + WriteOf(Doc.AsXmlNode());
        exit(Ret);
    end;

    procedure S_E1N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1N__(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_S_E1N__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure S_E1N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1N_e(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_S_E1N_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, '');
        end else begin
            P := XmlElement.Create('n', E1, '');
            HasP := true;
        end;
    end;

    procedure S_E1N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1N_x(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_S_E1N_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x');
        end else begin
            P := XmlElement.Create('n', E1, 'x');
            HasP := true;
        end;
    end;

    procedure S_E1N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1N_El(AsAdd), ',E1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_E1N_El(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E3);
        end else begin
            P := XmlElement.Create('n', E1, E3);
            HasP := true;
        end;
    end;

    procedure S_E1N_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1N_Tx(AsAdd), ',E1,T3,'));
    end;

    [TryFunction]
    local procedure Run_S_E1N_Tx(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T3);
        end else begin
            P := XmlElement.Create('n', E1, T3);
            HasP := true;
        end;
    end;

    procedure S_E1A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1A__(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1A__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure S_E1A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1A_e(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1A_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, '');
        end else begin
            P := XmlElement.Create('n', E1, '');
            HasP := true;
        end;
    end;

    procedure S_E1A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1A_x(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1A_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x');
        end else begin
            P := XmlElement.Create('n', E1, 'x');
            HasP := true;
        end;
    end;

    procedure S_E1A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1A_El(AsAdd), ',E1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1A_El(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E3);
        end else begin
            P := XmlElement.Create('n', E1, E3);
            HasP := true;
        end;
    end;

    procedure S_E1A_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1A_Tx(AsAdd), ',E1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1A_Tx(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T3);
        end else begin
            P := XmlElement.Create('n', E1, T3);
            HasP := true;
        end;
    end;

    procedure S_E1R__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1R__(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1R__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure S_E1R_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1R_e(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1R_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, '');
        end else begin
            P := XmlElement.Create('n', E1, '');
            HasP := true;
        end;
    end;

    procedure S_E1R_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1R_x(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1R_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x');
        end else begin
            P := XmlElement.Create('n', E1, 'x');
            HasP := true;
        end;
    end;

    procedure S_E1R_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1R_El(AsAdd), ',E1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1R_El(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E3);
        end else begin
            P := XmlElement.Create('n', E1, E3);
            HasP := true;
        end;
    end;

    procedure S_E1R_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1R_Tx(AsAdd), ',E1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_E1R_Tx(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T3);
        end else begin
            P := XmlElement.Create('n', E1, T3);
            HasP := true;
        end;
    end;

    procedure S_E1D__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1D__(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_E1D__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure S_E1D_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1D_e(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_E1D_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, '');
        end else begin
            P := XmlElement.Create('n', E1, '');
            HasP := true;
        end;
    end;

    procedure S_E1D_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1D_x(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_E1D_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x');
        end else begin
            P := XmlElement.Create('n', E1, 'x');
            HasP := true;
        end;
    end;

    procedure S_E1D_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1D_El(AsAdd), ',E1,E3,Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_E1D_El(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E3);
        end else begin
            P := XmlElement.Create('n', E1, E3);
            HasP := true;
        end;
    end;

    procedure S_E1D_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_E1D_Tx(AsAdd), ',E1,T3,Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_E1D_Tx(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T3);
        end else begin
            P := XmlElement.Create('n', E1, T3);
            HasP := true;
        end;
    end;

    procedure S_T1N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1N__(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_S_T1N__(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1);
        end else begin
            P := XmlElement.Create('n', T1);
            HasP := true;
        end;
    end;

    procedure S_T1N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1N_e(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_S_T1N_e(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, '');
        end else begin
            P := XmlElement.Create('n', T1, '');
            HasP := true;
        end;
    end;

    procedure S_T1N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1N_x(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_S_T1N_x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x');
        end else begin
            P := XmlElement.Create('n', T1, 'x');
            HasP := true;
        end;
    end;

    procedure S_T1N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1N_El(AsAdd), ',T1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_T1N_El(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E3);
        end else begin
            P := XmlElement.Create('n', T1, E3);
            HasP := true;
        end;
    end;

    procedure S_T1N_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1N_Tx(AsAdd), ',T1,T3,'));
    end;

    [TryFunction]
    local procedure Run_S_T1N_Tx(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T3);
        end else begin
            P := XmlElement.Create('n', T1, T3);
            HasP := true;
        end;
    end;

    procedure S_T1A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1A__(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1A__(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1);
        end else begin
            P := XmlElement.Create('n', T1);
            HasP := true;
        end;
    end;

    procedure S_T1A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1A_e(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1A_e(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, '');
        end else begin
            P := XmlElement.Create('n', T1, '');
            HasP := true;
        end;
    end;

    procedure S_T1A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1A_x(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1A_x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x');
        end else begin
            P := XmlElement.Create('n', T1, 'x');
            HasP := true;
        end;
    end;

    procedure S_T1A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1A_El(AsAdd), ',T1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1A_El(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E3);
        end else begin
            P := XmlElement.Create('n', T1, E3);
            HasP := true;
        end;
    end;

    procedure S_T1A_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1A_Tx(AsAdd), ',T1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1A_Tx(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T3);
        end else begin
            P := XmlElement.Create('n', T1, T3);
            HasP := true;
        end;
    end;

    procedure S_T1R__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1R__(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1R__(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1);
        end else begin
            P := XmlElement.Create('n', T1);
            HasP := true;
        end;
    end;

    procedure S_T1R_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1R_e(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1R_e(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, '');
        end else begin
            P := XmlElement.Create('n', T1, '');
            HasP := true;
        end;
    end;

    procedure S_T1R_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1R_x(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1R_x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x');
        end else begin
            P := XmlElement.Create('n', T1, 'x');
            HasP := true;
        end;
    end;

    procedure S_T1R_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1R_El(AsAdd), ',T1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1R_El(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E3);
        end else begin
            P := XmlElement.Create('n', T1, E3);
            HasP := true;
        end;
    end;

    procedure S_T1R_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_T1R_Tx(AsAdd), ',T1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_T1R_Tx(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T3);
        end else begin
            P := XmlElement.Create('n', T1, T3);
            HasP := true;
        end;
    end;

    procedure S_M1N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1N__(AsAdd), ',M1,'));
    end;

    [TryFunction]
    local procedure Run_S_M1N__(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1);
        end else begin
            P := XmlElement.Create('n', M1);
            HasP := true;
        end;
    end;

    procedure S_M1N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1N_e(AsAdd), ',M1,'));
    end;

    [TryFunction]
    local procedure Run_S_M1N_e(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, '');
        end else begin
            P := XmlElement.Create('n', M1, '');
            HasP := true;
        end;
    end;

    procedure S_M1N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1N_x(AsAdd), ',M1,'));
    end;

    [TryFunction]
    local procedure Run_S_M1N_x(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, 'x');
        end else begin
            P := XmlElement.Create('n', M1, 'x');
            HasP := true;
        end;
    end;

    procedure S_M1N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1N_El(AsAdd), ',M1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_M1N_El(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, E3);
        end else begin
            P := XmlElement.Create('n', M1, E3);
            HasP := true;
        end;
    end;

    procedure S_M1N_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1N_Tx(AsAdd), ',M1,T3,'));
    end;

    [TryFunction]
    local procedure Run_S_M1N_Tx(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, T3);
        end else begin
            P := XmlElement.Create('n', M1, T3);
            HasP := true;
        end;
    end;

    procedure S_M1A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1A__(AsAdd), ',M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1A__(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1);
        end else begin
            P := XmlElement.Create('n', M1);
            HasP := true;
        end;
    end;

    procedure S_M1A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1A_e(AsAdd), ',M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1A_e(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, '');
        end else begin
            P := XmlElement.Create('n', M1, '');
            HasP := true;
        end;
    end;

    procedure S_M1A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1A_x(AsAdd), ',M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1A_x(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, 'x');
        end else begin
            P := XmlElement.Create('n', M1, 'x');
            HasP := true;
        end;
    end;

    procedure S_M1A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1A_El(AsAdd), ',M1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1A_El(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, E3);
        end else begin
            P := XmlElement.Create('n', M1, E3);
            HasP := true;
        end;
    end;

    procedure S_M1A_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1A_Tx(AsAdd), ',M1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1A_Tx(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, T3);
        end else begin
            P := XmlElement.Create('n', M1, T3);
            HasP := true;
        end;
    end;

    procedure S_M1R__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1R__(AsAdd), ',M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1R__(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1);
        end else begin
            P := XmlElement.Create('n', M1);
            HasP := true;
        end;
    end;

    procedure S_M1R_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1R_e(AsAdd), ',M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1R_e(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, '');
        end else begin
            P := XmlElement.Create('n', M1, '');
            HasP := true;
        end;
    end;

    procedure S_M1R_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1R_x(AsAdd), ',M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1R_x(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, 'x');
        end else begin
            P := XmlElement.Create('n', M1, 'x');
            HasP := true;
        end;
    end;

    procedure S_M1R_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1R_El(AsAdd), ',M1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1R_El(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, E3);
        end else begin
            P := XmlElement.Create('n', M1, E3);
            HasP := true;
        end;
    end;

    procedure S_M1R_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_M1R_Tx(AsAdd), ',M1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_M1R_Tx(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(M1, T3);
        end else begin
            P := XmlElement.Create('n', M1, T3);
            HasP := true;
        end;
    end;

    procedure S_D1N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1N__(AsAdd), ',D1,'));
    end;

    [TryFunction]
    local procedure Run_S_D1N__(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1);
        end else begin
            P := XmlElement.Create('n', D1);
            HasP := true;
        end;
    end;

    procedure S_D1N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1N_e(AsAdd), ',D1,'));
    end;

    [TryFunction]
    local procedure Run_S_D1N_e(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, '');
        end else begin
            P := XmlElement.Create('n', D1, '');
            HasP := true;
        end;
    end;

    procedure S_D1N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1N_x(AsAdd), ',D1,'));
    end;

    [TryFunction]
    local procedure Run_S_D1N_x(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, 'x');
        end else begin
            P := XmlElement.Create('n', D1, 'x');
            HasP := true;
        end;
    end;

    procedure S_D1N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1N_El(AsAdd), ',D1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_D1N_El(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, E3);
        end else begin
            P := XmlElement.Create('n', D1, E3);
            HasP := true;
        end;
    end;

    procedure S_D1N_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1N_Tx(AsAdd), ',D1,T3,'));
    end;

    [TryFunction]
    local procedure Run_S_D1N_Tx(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, T3);
        end else begin
            P := XmlElement.Create('n', D1, T3);
            HasP := true;
        end;
    end;

    procedure S_D1A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1A__(AsAdd), ',D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1A__(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1);
        end else begin
            P := XmlElement.Create('n', D1);
            HasP := true;
        end;
    end;

    procedure S_D1A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1A_e(AsAdd), ',D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1A_e(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, '');
        end else begin
            P := XmlElement.Create('n', D1, '');
            HasP := true;
        end;
    end;

    procedure S_D1A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1A_x(AsAdd), ',D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1A_x(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, 'x');
        end else begin
            P := XmlElement.Create('n', D1, 'x');
            HasP := true;
        end;
    end;

    procedure S_D1A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1A_El(AsAdd), ',D1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1A_El(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, E3);
        end else begin
            P := XmlElement.Create('n', D1, E3);
            HasP := true;
        end;
    end;

    procedure S_D1A_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1A_Tx(AsAdd), ',D1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1A_Tx(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, T3);
        end else begin
            P := XmlElement.Create('n', D1, T3);
            HasP := true;
        end;
    end;

    procedure S_D1R__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1R__(AsAdd), ',D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1R__(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1);
        end else begin
            P := XmlElement.Create('n', D1);
            HasP := true;
        end;
    end;

    procedure S_D1R_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1R_e(AsAdd), ',D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1R_e(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, '');
        end else begin
            P := XmlElement.Create('n', D1, '');
            HasP := true;
        end;
    end;

    procedure S_D1R_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1R_x(AsAdd), ',D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1R_x(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, 'x');
        end else begin
            P := XmlElement.Create('n', D1, 'x');
            HasP := true;
        end;
    end;

    procedure S_D1R_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1R_El(AsAdd), ',D1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1R_El(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, E3);
        end else begin
            P := XmlElement.Create('n', D1, E3);
            HasP := true;
        end;
    end;

    procedure S_D1R_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_D1R_Tx(AsAdd), ',D1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_D1R_Tx(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(D1, T3);
        end else begin
            P := XmlElement.Create('n', D1, T3);
            HasP := true;
        end;
    end;

    procedure S_I1N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1N__(AsAdd), ',I1,'));
    end;

    [TryFunction]
    local procedure Run_S_I1N__(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1);
        end else begin
            P := XmlElement.Create('n', I1);
            HasP := true;
        end;
    end;

    procedure S_I1N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1N_e(AsAdd), ',I1,'));
    end;

    [TryFunction]
    local procedure Run_S_I1N_e(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, '');
        end else begin
            P := XmlElement.Create('n', I1, '');
            HasP := true;
        end;
    end;

    procedure S_I1N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1N_x(AsAdd), ',I1,'));
    end;

    [TryFunction]
    local procedure Run_S_I1N_x(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, 'x');
        end else begin
            P := XmlElement.Create('n', I1, 'x');
            HasP := true;
        end;
    end;

    procedure S_I1N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1N_El(AsAdd), ',I1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_I1N_El(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, E3);
        end else begin
            P := XmlElement.Create('n', I1, E3);
            HasP := true;
        end;
    end;

    procedure S_I1N_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1N_Tx(AsAdd), ',I1,T3,'));
    end;

    [TryFunction]
    local procedure Run_S_I1N_Tx(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, T3);
        end else begin
            P := XmlElement.Create('n', I1, T3);
            HasP := true;
        end;
    end;

    procedure S_I1A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1A__(AsAdd), ',I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1A__(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1);
        end else begin
            P := XmlElement.Create('n', I1);
            HasP := true;
        end;
    end;

    procedure S_I1A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1A_e(AsAdd), ',I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1A_e(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, '');
        end else begin
            P := XmlElement.Create('n', I1, '');
            HasP := true;
        end;
    end;

    procedure S_I1A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1A_x(AsAdd), ',I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1A_x(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, 'x');
        end else begin
            P := XmlElement.Create('n', I1, 'x');
            HasP := true;
        end;
    end;

    procedure S_I1A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1A_El(AsAdd), ',I1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1A_El(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, E3);
        end else begin
            P := XmlElement.Create('n', I1, E3);
            HasP := true;
        end;
    end;

    procedure S_I1A_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1A_Tx(AsAdd), ',I1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1A_Tx(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, T3);
        end else begin
            P := XmlElement.Create('n', I1, T3);
            HasP := true;
        end;
    end;

    procedure S_I1R__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1R__(AsAdd), ',I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1R__(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1);
        end else begin
            P := XmlElement.Create('n', I1);
            HasP := true;
        end;
    end;

    procedure S_I1R_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1R_e(AsAdd), ',I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1R_e(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, '');
        end else begin
            P := XmlElement.Create('n', I1, '');
            HasP := true;
        end;
    end;

    procedure S_I1R_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1R_x(AsAdd), ',I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1R_x(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, 'x');
        end else begin
            P := XmlElement.Create('n', I1, 'x');
            HasP := true;
        end;
    end;

    procedure S_I1R_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1R_El(AsAdd), ',I1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1R_El(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, E3);
        end else begin
            P := XmlElement.Create('n', I1, E3);
            HasP := true;
        end;
    end;

    procedure S_I1R_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_I1R_Tx(AsAdd), ',I1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_I1R_Tx(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(I1, T3);
        end else begin
            P := XmlElement.Create('n', I1, T3);
            HasP := true;
        end;
    end;

    procedure S_A1N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1N__(AsAdd), ',A1,'));
    end;

    [TryFunction]
    local procedure Run_S_A1N__(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1);
        end else begin
            P := XmlElement.Create('n', A1);
            HasP := true;
        end;
    end;

    procedure S_A1N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1N_e(AsAdd), ',A1,'));
    end;

    [TryFunction]
    local procedure Run_S_A1N_e(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, '');
        end else begin
            P := XmlElement.Create('n', A1, '');
            HasP := true;
        end;
    end;

    procedure S_A1N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1N_x(AsAdd), ',A1,'));
    end;

    [TryFunction]
    local procedure Run_S_A1N_x(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, 'x');
        end else begin
            P := XmlElement.Create('n', A1, 'x');
            HasP := true;
        end;
    end;

    procedure S_A1N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1N_El(AsAdd), ',A1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_A1N_El(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, E3);
        end else begin
            P := XmlElement.Create('n', A1, E3);
            HasP := true;
        end;
    end;

    procedure S_A1N_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1N_Tx(AsAdd), ',A1,T3,'));
    end;

    [TryFunction]
    local procedure Run_S_A1N_Tx(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, T3);
        end else begin
            P := XmlElement.Create('n', A1, T3);
            HasP := true;
        end;
    end;

    procedure S_A1A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1A__(AsAdd), ',A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1A__(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1);
        end else begin
            P := XmlElement.Create('n', A1);
            HasP := true;
        end;
    end;

    procedure S_A1A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1A_e(AsAdd), ',A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1A_e(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, '');
        end else begin
            P := XmlElement.Create('n', A1, '');
            HasP := true;
        end;
    end;

    procedure S_A1A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1A_x(AsAdd), ',A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1A_x(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, 'x');
        end else begin
            P := XmlElement.Create('n', A1, 'x');
            HasP := true;
        end;
    end;

    procedure S_A1A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1A_El(AsAdd), ',A1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1A_El(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, E3);
        end else begin
            P := XmlElement.Create('n', A1, E3);
            HasP := true;
        end;
    end;

    procedure S_A1A_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1A_Tx(AsAdd), ',A1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1A_Tx(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, T3);
        end else begin
            P := XmlElement.Create('n', A1, T3);
            HasP := true;
        end;
    end;

    procedure S_A1R__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1R__(AsAdd), ',A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1R__(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1);
        end else begin
            P := XmlElement.Create('n', A1);
            HasP := true;
        end;
    end;

    procedure S_A1R_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1R_e(AsAdd), ',A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1R_e(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, '');
        end else begin
            P := XmlElement.Create('n', A1, '');
            HasP := true;
        end;
    end;

    procedure S_A1R_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1R_x(AsAdd), ',A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1R_x(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, 'x');
        end else begin
            P := XmlElement.Create('n', A1, 'x');
            HasP := true;
        end;
    end;

    procedure S_A1R_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1R_El(AsAdd), ',A1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1R_El(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, E3);
        end else begin
            P := XmlElement.Create('n', A1, E3);
            HasP := true;
        end;
    end;

    procedure S_A1R_Tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_A1R_Tx(AsAdd), ',A1,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_A1R_Tx(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, T3);
        end else begin
            P := XmlElement.Create('n', A1, T3);
            HasP := true;
        end;
    end;

    procedure S_NEN__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NEN__(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_S_NEN__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure S_NEN_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NEN_e(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_S_NEN_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, '');
        end else begin
            P := XmlElement.Create('n', N1, '');
            HasP := true;
        end;
    end;

    procedure S_NEN_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NEN_x(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_S_NEN_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure S_NEA__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NEA__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NEA__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure S_NEA_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NEA_e(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NEA_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, '');
        end else begin
            P := XmlElement.Create('n', N1, '');
            HasP := true;
        end;
    end;

    procedure S_NEA_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NEA_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NEA_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure S_NER__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NER__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NER__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure S_NER_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NER_e(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NER_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, '');
        end else begin
            P := XmlElement.Create('n', N1, '');
            HasP := true;
        end;
    end;

    procedure S_NER_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NER_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NER_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure S_NED__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NED__(AsAdd), ',Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_NED__(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure S_NED_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NED_e(AsAdd), ',Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_NED_e(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, '');
        end else begin
            P := XmlElement.Create('n', N1, '');
            HasP := true;
        end;
    end;

    procedure S_NED_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NED_x(AsAdd), ',Doc,'));
    end;

    [TryFunction]
    local procedure Run_S_NED_x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        N1 := E1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure S_NTN__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTN__(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_S_NTN__(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure S_NTN_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTN_e(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_S_NTN_e(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, '');
        end else begin
            P := XmlElement.Create('n', N1, '');
            HasP := true;
        end;
    end;

    procedure S_NTN_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTN_x(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_S_NTN_x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure S_NTA__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTA__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NTA__(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure S_NTA_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTA_e(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NTA_e(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, '');
        end else begin
            P := XmlElement.Create('n', N1, '');
            HasP := true;
        end;
    end;

    procedure S_NTA_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTA_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NTA_x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure S_NTR__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTR__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NTR__(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure S_NTR_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTR_e(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NTR_e(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, '');
        end else begin
            P := XmlElement.Create('n', N1, '');
            HasP := true;
        end;
    end;

    procedure S_NTR_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_NTR_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_S_NTR_x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        N1 := T1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure S_L0N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0N__(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_S_L0N__(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure S_L0N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0N_e(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_S_L0N_e(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, '');
        end else begin
            P := XmlElement.Create('n', L1, '');
            HasP := true;
        end;
    end;

    procedure S_L0N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0N_x(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_S_L0N_x(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, 'x');
        end else begin
            P := XmlElement.Create('n', L1, 'x');
            HasP := true;
        end;
    end;

    procedure S_L0N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0N_El(AsAdd), ',L1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_L0N_El(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        L1 := E2.GetChildNodes();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, E3);
        end else begin
            P := XmlElement.Create('n', L1, E3);
            HasP := true;
        end;
    end;

    procedure S_L0A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0A__(AsAdd), ',L1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L0A__(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure S_L0A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0A_e(AsAdd), ',L1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L0A_e(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, '');
        end else begin
            P := XmlElement.Create('n', L1, '');
            HasP := true;
        end;
    end;

    procedure S_L0A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0A_x(AsAdd), ',L1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L0A_x(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, 'x');
        end else begin
            P := XmlElement.Create('n', L1, 'x');
            HasP := true;
        end;
    end;

    procedure S_L0A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L0A_El(AsAdd), ',L1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L0A_El(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        L1 := E2.GetChildNodes();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, E3);
        end else begin
            P := XmlElement.Create('n', L1, E3);
            HasP := true;
        end;
    end;

    procedure S_L2N__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2N__(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_S_L2N__(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure S_L2N_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2N_e(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_S_L2N_e(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, '');
        end else begin
            P := XmlElement.Create('n', L1, '');
            HasP := true;
        end;
    end;

    procedure S_L2N_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2N_x(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_S_L2N_x(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, 'x');
        end else begin
            P := XmlElement.Create('n', L1, 'x');
            HasP := true;
        end;
    end;

    procedure S_L2N_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2N_El(AsAdd), ',L1,E3,'));
    end;

    [TryFunction]
    local procedure Run_S_L2N_El(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, E3);
        end else begin
            P := XmlElement.Create('n', L1, E3);
            HasP := true;
        end;
    end;

    procedure S_L2A__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2A__(AsAdd), ',L1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L2A__(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure S_L2A_e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2A_e(AsAdd), ',L1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L2A_e(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, '');
        end else begin
            P := XmlElement.Create('n', L1, '');
            HasP := true;
        end;
    end;

    procedure S_L2A_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2A_x(AsAdd), ',L1,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L2A_x(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, 'x');
        end else begin
            P := XmlElement.Create('n', L1, 'x');
            HasP := true;
        end;
    end;

    procedure S_L2A_El(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_S_L2A_El(AsAdd), ',L1,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_S_L2A_El(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, E3);
        end else begin
            P := XmlElement.Create('n', L1, E3);
            HasP := true;
        end;
    end;

    procedure B_E1N_E2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_E2N(AsAdd), ',E1,E2,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_E2N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1N_E2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_E2A(AsAdd), ',E1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_E2A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1N_E2R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_E2R(AsAdd), ',E1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_E2R(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        E2.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1N_E2D(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_E2D(AsAdd), ',E1,E2,Doc,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_E2D(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        Doc := XmlDocument.Create();
        Doc.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1N_T2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_T2N(AsAdd), ',E1,T2,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_T2N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure B_E1N_T2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_T2A(AsAdd), ',E1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_T2A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure B_E1N_T2R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_T2R(AsAdd), ',E1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_T2R(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        T2.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure B_E1N_M1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_M1N(AsAdd), ',E1,M1,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_M1N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        M1 := XmlComment.Create('m1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, M1);
        end else begin
            P := XmlElement.Create('n', E1, M1);
            HasP := true;
        end;
    end;

    procedure B_E1N_M1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_M1A(AsAdd), ',E1,M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_M1A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, M1);
        end else begin
            P := XmlElement.Create('n', E1, M1);
            HasP := true;
        end;
    end;

    procedure B_E1N_M1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_M1R(AsAdd), ',E1,M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_M1R(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, M1);
        end else begin
            P := XmlElement.Create('n', E1, M1);
            HasP := true;
        end;
    end;

    procedure B_E1N_D1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_D1N(AsAdd), ',E1,D1,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_D1N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        D1 := XmlCData.Create('d1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, D1);
        end else begin
            P := XmlElement.Create('n', E1, D1);
            HasP := true;
        end;
    end;

    procedure B_E1N_D1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_D1A(AsAdd), ',E1,D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_D1A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, D1);
        end else begin
            P := XmlElement.Create('n', E1, D1);
            HasP := true;
        end;
    end;

    procedure B_E1N_D1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_D1R(AsAdd), ',E1,D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_D1R(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, D1);
        end else begin
            P := XmlElement.Create('n', E1, D1);
            HasP := true;
        end;
    end;

    procedure B_E1N_I1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_I1N(AsAdd), ',E1,I1,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_I1N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, I1);
        end else begin
            P := XmlElement.Create('n', E1, I1);
            HasP := true;
        end;
    end;

    procedure B_E1N_I1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_I1A(AsAdd), ',E1,I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_I1A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, I1);
        end else begin
            P := XmlElement.Create('n', E1, I1);
            HasP := true;
        end;
    end;

    procedure B_E1N_I1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_I1R(AsAdd), ',E1,I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_I1R(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, I1);
        end else begin
            P := XmlElement.Create('n', E1, I1);
            HasP := true;
        end;
    end;

    procedure B_E1N_A1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_A1N(AsAdd), ',E1,A1,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_A1N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A1 := XmlAttribute.Create('a1', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, A1);
        end else begin
            P := XmlElement.Create('n', E1, A1);
            HasP := true;
        end;
    end;

    procedure B_E1N_A1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_A1A(AsAdd), ',E1,A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_A1A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, A1);
        end else begin
            P := XmlElement.Create('n', E1, A1);
            HasP := true;
        end;
    end;

    procedure B_E1N_A1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_A1R(AsAdd), ',E1,A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_A1R(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, A1);
        end else begin
            P := XmlElement.Create('n', E1, A1);
            HasP := true;
        end;
    end;

    procedure B_E1A_E2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1A_E2N(AsAdd), ',E1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1A_E2N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E2 := XmlElement.Create('e2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1A_E2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1A_E2A(AsAdd), ',E1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1A_E2A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1A_T2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1A_T2N(AsAdd), ',E1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1A_T2N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure B_E1A_T2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1A_T2A(AsAdd), ',E1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1A_T2A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure B_E1R_E2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1R_E2N(AsAdd), ',E1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1R_E2N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        E2 := XmlElement.Create('e2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1R_E2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1R_E2A(AsAdd), ',E1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1R_E2A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure B_E1R_T2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1R_T2N(AsAdd), ',E1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1R_T2N(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure B_E1R_T2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1R_T2A(AsAdd), ',E1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1R_T2A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure B_E1N_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_same(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1N_same3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_same3(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_same3(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1N_sameX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1N_sameX(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_B_E1N_sameX(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x', E1);
        end else begin
            P := XmlElement.Create('n', E1, 'x', E1);
            HasP := true;
        end;
    end;

    procedure B_E1A_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1A_same(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1A_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1A_same3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1A_same3(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1A_same3(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1A_sameX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1A_sameX(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1A_sameX(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x', E1);
        end else begin
            P := XmlElement.Create('n', E1, 'x', E1);
            HasP := true;
        end;
    end;

    procedure B_E1R_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1R_same(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1R_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1R_same3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1R_same3(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1R_same3(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1R_sameX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1R_sameX(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_E1R_sameX(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x', E1);
        end else begin
            P := XmlElement.Create('n', E1, 'x', E1);
            HasP := true;
        end;
    end;

    procedure B_E1D_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1D_same(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_B_E1D_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1D_same3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1D_same3(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_B_E1D_same3(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1, E1);
            HasP := true;
        end;
    end;

    procedure B_E1D_sameX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_E1D_sameX(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_B_E1D_sameX(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x', E1);
        end else begin
            P := XmlElement.Create('n', E1, 'x', E1);
            HasP := true;
        end;
    end;

    procedure B_T1N_E2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_E2N(AsAdd), ',T1,E2,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_E2N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('e2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1N_E2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_E2A(AsAdd), ',T1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_E2A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1N_E2R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_E2R(AsAdd), ',T1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_E2R(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        E2.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1N_E2D(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_E2D(AsAdd), ',T1,E2,Doc,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_E2D(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('e2');
        Doc := XmlDocument.Create();
        Doc.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1N_T2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_T2N(AsAdd), ',T1,T2,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_T2N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure B_T1N_T2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_T2A(AsAdd), ',T1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_T2A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure B_T1N_T2R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_T2R(AsAdd), ',T1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_T2R(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        T2.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure B_T1N_M1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_M1N(AsAdd), ',T1,M1,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_M1N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        M1 := XmlComment.Create('m1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, M1);
        end else begin
            P := XmlElement.Create('n', T1, M1);
            HasP := true;
        end;
    end;

    procedure B_T1N_M1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_M1A(AsAdd), ',T1,M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_M1A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, M1);
        end else begin
            P := XmlElement.Create('n', T1, M1);
            HasP := true;
        end;
    end;

    procedure B_T1N_M1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_M1R(AsAdd), ',T1,M1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_M1R(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, M1);
        end else begin
            P := XmlElement.Create('n', T1, M1);
            HasP := true;
        end;
    end;

    procedure B_T1N_D1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_D1N(AsAdd), ',T1,D1,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_D1N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        D1 := XmlCData.Create('d1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, D1);
        end else begin
            P := XmlElement.Create('n', T1, D1);
            HasP := true;
        end;
    end;

    procedure B_T1N_D1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_D1A(AsAdd), ',T1,D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_D1A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, D1);
        end else begin
            P := XmlElement.Create('n', T1, D1);
            HasP := true;
        end;
    end;

    procedure B_T1N_D1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_D1R(AsAdd), ',T1,D1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_D1R(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, D1);
        end else begin
            P := XmlElement.Create('n', T1, D1);
            HasP := true;
        end;
    end;

    procedure B_T1N_I1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_I1N(AsAdd), ',T1,I1,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_I1N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, I1);
        end else begin
            P := XmlElement.Create('n', T1, I1);
            HasP := true;
        end;
    end;

    procedure B_T1N_I1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_I1A(AsAdd), ',T1,I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_I1A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, I1);
        end else begin
            P := XmlElement.Create('n', T1, I1);
            HasP := true;
        end;
    end;

    procedure B_T1N_I1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_I1R(AsAdd), ',T1,I1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_I1R(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, I1);
        end else begin
            P := XmlElement.Create('n', T1, I1);
            HasP := true;
        end;
    end;

    procedure B_T1N_A1N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_A1N(AsAdd), ',T1,A1,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_A1N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        A1 := XmlAttribute.Create('a1', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, A1);
        end else begin
            P := XmlElement.Create('n', T1, A1);
            HasP := true;
        end;
    end;

    procedure B_T1N_A1A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_A1A(AsAdd), ',T1,A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_A1A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, A1);
        end else begin
            P := XmlElement.Create('n', T1, A1);
            HasP := true;
        end;
    end;

    procedure B_T1N_A1R(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_A1R(AsAdd), ',T1,A1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_A1R(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, A1);
        end else begin
            P := XmlElement.Create('n', T1, A1);
            HasP := true;
        end;
    end;

    procedure B_T1A_E2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1A_E2N(AsAdd), ',T1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1A_E2N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        E2 := XmlElement.Create('e2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1A_E2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1A_E2A(AsAdd), ',T1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1A_E2A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1A_T2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1A_T2N(AsAdd), ',T1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1A_T2N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure B_T1A_T2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1A_T2A(AsAdd), ',T1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1A_T2A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure B_T1R_E2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1R_E2N(AsAdd), ',T1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1R_E2N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        E2 := XmlElement.Create('e2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1R_E2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1R_E2A(AsAdd), ',T1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1R_E2A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2);
        end else begin
            P := XmlElement.Create('n', T1, E2);
            HasP := true;
        end;
    end;

    procedure B_T1R_T2N(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1R_T2N(AsAdd), ',T1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1R_T2N(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure B_T1R_T2A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1R_T2A(AsAdd), ',T1,T2,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1R_T2A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure B_T1N_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_same(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_same(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T1);
        end else begin
            P := XmlElement.Create('n', T1, T1);
            HasP := true;
        end;
    end;

    procedure B_T1N_same3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_same3(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_same3(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T1, T1);
        end else begin
            P := XmlElement.Create('n', T1, T1, T1);
            HasP := true;
        end;
    end;

    procedure B_T1N_sameX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1N_sameX(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_B_T1N_sameX(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x', T1);
        end else begin
            P := XmlElement.Create('n', T1, 'x', T1);
            HasP := true;
        end;
    end;

    procedure B_T1A_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1A_same(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1A_same(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T1);
        end else begin
            P := XmlElement.Create('n', T1, T1);
            HasP := true;
        end;
    end;

    procedure B_T1A_same3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1A_same3(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1A_same3(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T1, T1);
        end else begin
            P := XmlElement.Create('n', T1, T1, T1);
            HasP := true;
        end;
    end;

    procedure B_T1A_sameX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1A_sameX(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1A_sameX(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x', T1);
        end else begin
            P := XmlElement.Create('n', T1, 'x', T1);
            HasP := true;
        end;
    end;

    procedure B_T1R_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1R_same(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1R_same(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T1);
        end else begin
            P := XmlElement.Create('n', T1, T1);
            HasP := true;
        end;
    end;

    procedure B_T1R_same3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1R_same3(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1R_same3(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T1, T1);
        end else begin
            P := XmlElement.Create('n', T1, T1, T1);
            HasP := true;
        end;
    end;

    procedure B_T1R_sameX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_T1R_sameX(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_B_T1R_sameX(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T1.Remove();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x', T1);
        end else begin
            P := XmlElement.Create('n', T1, 'x', T1);
            HasP := true;
        end;
    end;

    procedure B_parent_child(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_B_parent_child(AsAdd), ',E1,E2,'));
    end;

    [TryFunction]
    local procedure Run_B_parent_child(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E1.Add(XmlElement.Create('k1'));
        E2 := XmlElement.Create('x');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure T_QE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_T_QE(AsAdd), ',E1,E2,Q,'));
    end;

    [TryFunction]
    local procedure Run_T_QE(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2);
        end else begin
            P := XmlElement.Create('n', E1, E2);
            HasP := true;
        end;
    end;

    procedure T_QEr(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_T_QEr(AsAdd), ',E2,E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_T_QEr(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E2, E1);
        end else begin
            P := XmlElement.Create('n', E2, E1);
            HasP := true;
        end;
    end;

    procedure T_QQ(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_T_QQ(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_T_QQ(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, Q);
        end else begin
            P := XmlElement.Create('n', E1, Q);
            HasP := true;
        end;
    end;

    procedure T_QQ2(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_T_QQ2(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_T_QQ2(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(Q, E1);
        end else begin
            P := XmlElement.Create('n', Q, E1);
            HasP := true;
        end;
    end;

    procedure T_QQ3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_T_QQ3(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_T_QQ3(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, Q, Q);
        end else begin
            P := XmlElement.Create('n', E1, Q, Q);
            HasP := true;
        end;
    end;

    procedure C_E3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_E3(AsAdd), ',E1,E2,E3,'));
    end;

    [TryFunction]
    local procedure Run_C_E3(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2, E3);
        end else begin
            P := XmlElement.Create('n', E1, E2, E3);
            HasP := true;
        end;
    end;

    procedure C_E3A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_E3A(AsAdd), ',E1,E2,E3,Q,'));
    end;

    [TryFunction]
    local procedure Run_C_E3A(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        E2.Remove();
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2, E3);
        end else begin
            P := XmlElement.Create('n', E1, E2, E3);
            HasP := true;
        end;
    end;

    procedure C_T3(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_T3(AsAdd), ',T1,T2,T3,'));
    end;

    [TryFunction]
    local procedure Run_C_T3(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T2 := XmlText.Create('t2');
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2, T3);
        end else begin
            P := XmlElement.Create('n', T1, T2, T3);
            HasP := true;
        end;
    end;

    procedure C_T3A(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_T3A(AsAdd), ',T1,T2,T3,Q,'));
    end;

    [TryFunction]
    local procedure Run_C_T3A(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        Q.Add(T1);
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        T2.Remove();
        T3 := XmlText.Create('t3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2, T3);
        end else begin
            P := XmlElement.Create('n', T1, T2, T3);
            HasP := true;
        end;
    end;

    procedure C_T2x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_T2x(AsAdd), ',T1,T2,'));
    end;

    [TryFunction]
    local procedure Run_C_T2x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x', T2);
        end else begin
            P := XmlElement.Create('n', T1, 'x', T2);
            HasP := true;
        end;
    end;

    procedure C_Tx2(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_Tx2(AsAdd), ',T1,E2,'));
    end;

    [TryFunction]
    local procedure Run_C_Tx2(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('e2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, E2, 'x');
        end else begin
            P := XmlElement.Create('n', T1, E2, 'x');
            HasP := true;
        end;
    end;

    procedure C_Txy(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_Txy(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_C_Txy(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x', 'y');
        end else begin
            P := XmlElement.Create('n', T1, 'x', 'y');
            HasP := true;
        end;
    end;

    procedure C_Exy(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_Exy(AsAdd), ',E1,T2,'));
    end;

    [TryFunction]
    local procedure Run_C_Exy(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x', 'y', T2);
        end else begin
            P := XmlElement.Create('n', E1, 'x', 'y', T2);
            HasP := true;
        end;
    end;

    procedure C_ETE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_ETE(AsAdd), ',E1,T2,E3,'));
    end;

    [TryFunction]
    local procedure Run_C_ETE(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T2 := XmlText.Create('t2');
        E3 := XmlElement.Create('e3');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2, E3);
        end else begin
            P := XmlElement.Create('n', E1, T2, E3);
            HasP := true;
        end;
    end;

    procedure C_EEEE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_EEEE(AsAdd), ',E1,E2,E3,E4,'));
    end;

    [TryFunction]
    local procedure Run_C_EEEE(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        E3 := XmlElement.Create('e3');
        E4 := XmlElement.Create('e4');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E2, E3, E4);
        end else begin
            P := XmlElement.Create('n', E1, E2, E3, E4);
            HasP := true;
        end;
    end;

    procedure C_AEn(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_AEn(AsAdd), ',A1,E1,T1,'));
    end;

    [TryFunction]
    local procedure Run_C_AEn(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        E1 := XmlElement.Create('e1');
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, E1, T1);
        end else begin
            P := XmlElement.Create('n', A1, E1, T1);
            HasP := true;
        end;
    end;

    procedure C_EAn(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_EAn(AsAdd), ',E1,A1,'));
    end;

    [TryFunction]
    local procedure Run_C_EAn(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A1 := XmlAttribute.Create('a1', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, A1);
        end else begin
            P := XmlElement.Create('n', E1, A1);
            HasP := true;
        end;
    end;

    procedure C_EAT(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_EAT(AsAdd), ',E1,A1,T1,'));
    end;

    [TryFunction]
    local procedure Run_C_EAT(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A1 := XmlAttribute.Create('a1', 'v');
        T1 := XmlText.Create('t1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, A1, T1);
        end else begin
            P := XmlElement.Create('n', E1, A1, T1);
            HasP := true;
        end;
    end;

    procedure C_AA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_AA(AsAdd), ',A1,A2,'));
    end;

    [TryFunction]
    local procedure Run_C_AA(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        A2 := XmlAttribute.Create('a2', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, A2);
        end else begin
            P := XmlElement.Create('n', A1, A2);
            HasP := true;
        end;
    end;

    procedure C_AAs(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_AAs(AsAdd), ',A1,'));
    end;

    [TryFunction]
    local procedure Run_C_AAs(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(A1, A1);
        end else begin
            P := XmlElement.Create('n', A1, A1);
            HasP := true;
        end;
    end;

    procedure C_EAA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_EAA(AsAdd), ',E1,A1,A2,'));
    end;

    [TryFunction]
    local procedure Run_C_EAA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A1 := XmlAttribute.Create('a1', 'v');
        A2 := XmlAttribute.Create('a2', 'v');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, A1, A2);
        end else begin
            P := XmlElement.Create('n', E1, A1, A2);
            HasP := true;
        end;
    end;

    procedure C_EMDI(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_EMDI(AsAdd), ',E1,M1,D1,I1,'));
    end;

    [TryFunction]
    local procedure Run_C_EMDI(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        M1 := XmlComment.Create('m1');
        D1 := XmlCData.Create('d1');
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, M1, D1, I1);
        end else begin
            P := XmlElement.Create('n', E1, M1, D1, I1);
            HasP := true;
        end;
    end;

    procedure C_TMD(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_TMD(AsAdd), ',T1,M1,D1,'));
    end;

    [TryFunction]
    local procedure Run_C_TMD(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        M1 := XmlComment.Create('m1');
        D1 := XmlCData.Create('d1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, M1, D1);
        end else begin
            P := XmlElement.Create('n', T1, M1, D1);
            HasP := true;
        end;
    end;

    procedure C_NE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_NE(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_C_NE(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        N1 := E2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure C_EN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_EN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_C_EN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        N1 := E2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, E1);
        end else begin
            P := XmlElement.Create('n', N1, E1);
            HasP := true;
        end;
    end;

    procedure C_EL(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_EL(AsAdd), ',E1,L1,'));
    end;

    [TryFunction]
    local procedure Run_C_EL(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, L1);
        end else begin
            P := XmlElement.Create('n', E1, L1);
            HasP := true;
        end;
    end;

    procedure C_ELE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_ELE(AsAdd), ',E1,L1,E3,'));
    end;

    [TryFunction]
    local procedure Run_C_ELE(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E3 := XmlElement.Create('e3');
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, L1, E3);
        end else begin
            P := XmlElement.Create('n', E1, L1, E3);
            HasP := true;
        end;
    end;

    procedure C_ELL(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_ELL(AsAdd), ',E1,L1,'));
    end;

    [TryFunction]
    local procedure Run_C_ELL(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, L1, L1);
        end else begin
            P := XmlElement.Create('n', E1, L1, L1);
            HasP := true;
        end;
    end;

    procedure C_LL(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_LL(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_C_LL(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, L1);
        end else begin
            P := XmlElement.Create('n', L1, L1);
            HasP := true;
        end;
    end;

    procedure C_TL(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_C_TL(AsAdd), ',T1,L1,'));
    end;

    [TryFunction]
    local procedure Run_C_TL(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, L1);
        end else begin
            P := XmlElement.Create('n', T1, L1);
            HasP := true;
        end;
    end;

    procedure L_el1(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_el1(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_el1(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_el1x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_el1x(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_el1x(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        E2.Add(XmlElement.Create('ce2'));
        E2.Add('z');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_el2(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_el2(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_el2(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce1'));
        E2.Add(XmlElement.Create('ce2'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_elat(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_elat(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_elat(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E3 := XmlElement.Create('ce'); E3.SetAttribute('z', '1'); E3.Add('in'); E2.Add(E3);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_nest(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_nest(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_nest(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E3 := XmlElement.Create('ce'); E3.Add(XmlElement.Create('cf')); E3.Add(XmlElement.Create('cg')); E2.Add(E3);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_tx(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_tx(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_tx(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_cm(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_cm(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_cm(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlComment.Create('cm'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_cd(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_cd(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_cd(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlCData.Create('cd'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_pi(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_pi(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_pi(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlProcessingInstruction.Create('pi', 'dd'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_txt2(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_txt2(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_txt2(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('a');
        E2.Add(XmlComment.Create('cm'));
        E2.Add('b');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_selE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_selE(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_selE(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        E2.Add(XmlElement.Create('ce'));
        E2.SelectNodes('ce', L1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_selEt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_selEt(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_selEt(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        E2.SelectNodes('ce', L1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_selA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_selA(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_selA(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.SetAttribute('k', 'v');
        E2.SelectNodes('@k', L1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_selT(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_selT(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_selT(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('c');
        E2.SelectNodes('text()', L1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_selNone(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_selNone(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_selNone(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('c');
        E2.SelectNodes('zz', L1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_desc(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_desc(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_desc(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E3 := XmlElement.Create('ce'); E3.Add('in'); E2.Add(E3);
        L1 := E2.GetDescendantNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_empty(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_empty(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_empty(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure L_LThenX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_LThenX(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_LThenX(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, 'x');
        end else begin
            P := XmlElement.Create('n', L1, 'x');
            HasP := true;
        end;
    end;

    procedure L_LThenEmpty(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_LThenEmpty(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_LThenEmpty(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, '');
        end else begin
            P := XmlElement.Create('n', L1, '');
            HasP := true;
        end;
    end;

    procedure L_EmptyListEmpty(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_EmptyListEmpty(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_L_EmptyListEmpty(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, '');
        end else begin
            P := XmlElement.Create('n', L1, '');
            HasP := true;
        end;
    end;

    procedure L_EmptyListThenE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_EmptyListThenE(AsAdd), ',L1,E3,'));
    end;

    [TryFunction]
    local procedure Run_L_EmptyListThenE(AsAdd: Boolean)
    begin
        Reset();
        E3 := XmlElement.Create('e3');
        E2 := XmlElement.Create('p');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1, E3);
        end else begin
            P := XmlElement.Create('n', L1, E3);
            HasP := true;
        end;
    end;

    procedure L_doc(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_L_doc(AsAdd), ',L1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_L_doc(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure X_NMN__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NMN__(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NMN__(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        N1 := M1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NMN_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NMN_x(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NMN_x(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        N1 := M1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NMA__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NMA__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NMA__(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        N1 := M1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NMA_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NMA_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NMA_x(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        N1 := M1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NMR__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NMR__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NMR__(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        N1 := M1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NMR_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NMR_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NMR_x(AsAdd: Boolean)
    begin
        Reset();
        M1 := XmlComment.Create('m1');
        Q.Add(M1);
        M1.Remove();
        N1 := M1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NDN__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NDN__(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NDN__(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        N1 := D1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NDN_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NDN_x(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NDN_x(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        N1 := D1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NDA__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NDA__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NDA__(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        N1 := D1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NDA_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NDA_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NDA_x(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        N1 := D1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NDR__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NDR__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NDR__(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        N1 := D1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NDR_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NDR_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NDR_x(AsAdd: Boolean)
    begin
        Reset();
        D1 := XmlCData.Create('d1');
        Q.Add(D1);
        D1.Remove();
        N1 := D1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NIN__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NIN__(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NIN__(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        N1 := I1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NIN_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NIN_x(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NIN_x(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        N1 := I1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NIA__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NIA__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NIA__(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        N1 := I1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NIA_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NIA_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NIA_x(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        N1 := I1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NIR__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NIR__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NIR__(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        N1 := I1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NIR_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NIR_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NIR_x(AsAdd: Boolean)
    begin
        Reset();
        I1 := XmlProcessingInstruction.Create('i1', 'dd');
        Q.Add(I1);
        I1.Remove();
        N1 := I1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NAN__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NAN__(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NAN__(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        N1 := A1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NAN_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NAN_x(AsAdd), ',,'));
    end;

    [TryFunction]
    local procedure Run_X_NAN_x(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        N1 := A1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NAA__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NAA__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NAA__(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        N1 := A1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NAA_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NAA_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NAA_x(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        N1 := A1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_NAR__(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NAR__(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NAR__(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        N1 := A1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1);
        end else begin
            P := XmlElement.Create('n', N1);
            HasP := true;
        end;
    end;

    procedure X_NAR_x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_NAR_x(AsAdd), ',Q,'));
    end;

    [TryFunction]
    local procedure Run_X_NAR_x(AsAdd: Boolean)
    begin
        Reset();
        A1 := XmlAttribute.Create('a1', 'v');
        Q.Add(A1);
        A1.Remove();
        N1 := A1.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(N1, 'x');
        end else begin
            P := XmlElement.Create('n', N1, 'x');
            HasP := true;
        end;
    end;

    procedure X_3NMN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NMN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NMN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        M2 := XmlComment.Create('m2');
        N1 := M2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NMNt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NMNt(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NMNt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        M2 := XmlComment.Create('m2');
        N1 := M2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NMA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NMA(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NMA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        M2 := XmlComment.Create('m2');
        Q.Add(M2);
        N1 := M2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NMAt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NMAt(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NMAt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        M2 := XmlComment.Create('m2');
        Q.Add(M2);
        N1 := M2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NDN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NDN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NDN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        D2 := XmlCData.Create('d2');
        N1 := D2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NDNt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NDNt(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NDNt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        D2 := XmlCData.Create('d2');
        N1 := D2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NDA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NDA(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NDA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        D2 := XmlCData.Create('d2');
        Q.Add(D2);
        N1 := D2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NDAt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NDAt(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NDAt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        D2 := XmlCData.Create('d2');
        Q.Add(D2);
        N1 := D2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NIN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NIN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NIN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        I2 := XmlProcessingInstruction.Create('i2', 'dd');
        N1 := I2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NINt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NINt(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NINt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        I2 := XmlProcessingInstruction.Create('i2', 'dd');
        N1 := I2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NIA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NIA(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NIA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        I2 := XmlProcessingInstruction.Create('i2', 'dd');
        Q.Add(I2);
        N1 := I2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NIAt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NIAt(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NIAt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        I2 := XmlProcessingInstruction.Create('i2', 'dd');
        Q.Add(I2);
        N1 := I2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NAN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NAN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NAN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A2 := XmlAttribute.Create('a2', 'v');
        N1 := A2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NANt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NANt(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NANt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        A2 := XmlAttribute.Create('a2', 'v');
        N1 := A2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NAA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NAA(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NAA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        A2 := XmlAttribute.Create('a2', 'v');
        Q.Add(A2);
        N1 := A2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NAAt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NAAt(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NAAt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        A2 := XmlAttribute.Create('a2', 'v');
        Q.Add(A2);
        N1 := A2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NTN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NTN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NTN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T2 := XmlText.Create('t2');
        N1 := T2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NTNt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NTNt(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NTNt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T2 := XmlText.Create('t2');
        N1 := T2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NTA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NTA(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NTA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        N1 := T2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NTAt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NTAt(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NTAt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        T2 := XmlText.Create('t2');
        Q.Add(T2);
        N1 := T2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NEN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NEN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NEN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        N1 := E2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NENt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NENt(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_3NENt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('e2');
        N1 := E2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NEA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NEA(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NEA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        N1 := E2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, N1);
        end else begin
            P := XmlElement.Create('n', E1, N1);
            HasP := true;
        end;
    end;

    procedure X_3NEAt(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_3NEAt(AsAdd), ',T1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_3NEAt(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('t1');
        E2 := XmlElement.Create('e2');
        Q.Add(E2);
        N1 := E2.AsXmlNode();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, N1);
        end else begin
            P := XmlElement.Create('n', T1, N1);
            HasP := true;
        end;
    end;

    procedure X_EKN(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKN(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_EKN(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure X_EKN_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKN_same(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_EKN_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure X_EKA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKA(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_EKA(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure X_EKA_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKA_same(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_EKA_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure X_EKR(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKR(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_EKR(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure X_EKR_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKR_same(AsAdd), ',E1,Q,'));
    end;

    [TryFunction]
    local procedure Run_X_EKR_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Q.Add(E1);
        E1.Remove();
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure X_EKD(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKD(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_X_EKD(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure X_EKD_same(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_EKD_same(AsAdd), ',E1,Doc,'));
    end;

    [TryFunction]
    local procedure Run_X_EKD_same(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        Doc := XmlDocument.Create();
        Doc.Add(E1);
        E1.Add('c');
        E1.Add(XmlElement.Create('ce'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, E1);
        end else begin
            P := XmlElement.Create('n', E1, E1);
            HasP := true;
        end;
    end;

    procedure X_T0(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_T0(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_T0(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1);
        end else begin
            P := XmlElement.Create('n', T1);
            HasP := true;
        end;
    end;

    procedure X_T0e(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_T0e(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_T0e(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, '');
        end else begin
            P := XmlElement.Create('n', T1, '');
            HasP := true;
        end;
    end;

    procedure X_T0x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_T0x(AsAdd), ',T1,'));
    end;

    [TryFunction]
    local procedure Run_X_T0x(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, 'x');
        end else begin
            P := XmlElement.Create('n', T1, 'x');
            HasP := true;
        end;
    end;

    procedure X_ET0(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_ET0(AsAdd), ',E1,T1,'));
    end;

    [TryFunction]
    local procedure Run_X_ET0(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T1 := XmlText.Create('');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T1);
        end else begin
            P := XmlElement.Create('n', E1, T1);
            HasP := true;
        end;
    end;

    procedure X_T0T(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_T0T(AsAdd), ',T1,T2,'));
    end;

    [TryFunction]
    local procedure Run_X_T0T(AsAdd: Boolean)
    begin
        Reset();
        T1 := XmlText.Create('');
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(T1, T2);
        end else begin
            P := XmlElement.Create('n', T1, T2);
            HasP := true;
        end;
    end;

    procedure X_ET0x(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_ET0x(AsAdd), ',E1,T1,'));
    end;

    [TryFunction]
    local procedure Run_X_ET0x(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        T1 := XmlText.Create('');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T1, 'x');
        end else begin
            P := XmlElement.Create('n', E1, T1, 'x');
            HasP := true;
        end;
    end;

    procedure X_Ens(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_Ens(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_Ens(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1', 'urn:x');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1);
        end else begin
            P := XmlElement.Create('n', E1);
            HasP := true;
        end;
    end;

    procedure X_Ens2(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_Ens2(AsAdd), ',E1,T2,'));
    end;

    [TryFunction]
    local procedure Run_X_Ens2(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1', 'urn:x');
        T2 := XmlText.Create('t2');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, T2);
        end else begin
            P := XmlElement.Create('n', E1, T2);
            HasP := true;
        end;
    end;

    procedure X_Eat(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_X_Eat(AsAdd), ',E1,'));
    end;

    [TryFunction]
    local procedure Run_X_Eat(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E1.SetAttribute('z', '1');
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'x');
        end else begin
            P := XmlElement.Create('n', E1, 'x');
            HasP := true;
        end;
    end;

    procedure Y_Lce(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_Lce(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_Lce(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('c');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildElements();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_Llive(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_Llive(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_Llive(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        E2.Add(XmlElement.Create('late'));
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_Lrem(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_Lrem(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_Lrem(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('c');
        L1 := E2.GetChildNodes();
        E2.RemoveNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LdescE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LdescE(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LdescE(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetDescendantElements();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LNsX(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LNsX(AsAdd), ',E1,L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LNsX(AsAdd: Boolean)
    begin
        Reset();
        E1 := XmlElement.Create('e1');
        E2 := XmlElement.Create('p');
        E2.Add(XmlElement.Create('ce'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(E1, 'urn:x', L1);
        end else begin
            P := XmlElement.Create('n', E1, 'urn:x', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescT(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescT(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescT(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('a<b&c>d');
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescE(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescE(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescE(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E3 := XmlElement.Create('ce'); E3.SetAttribute('z', 'x"y&<>''q'); E3.Add('a<b&'); E2.Add(E3);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescD(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescD(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescD(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlCData.Create('a<b&]]'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescC(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescC(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescC(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlComment.Create('a<b&'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescA(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescA(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescA(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.SetAttribute('k', 'a"b&<>');
        E2.SelectNodes('@k', L1);
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescNs(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescNs(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescNs(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E3 := XmlElement.Create('ce', 'urn:x'); E2.Add(E3);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescPre(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescPre(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescPre(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E3 := XmlElement.Create('ce', 'urn:x'); E3.Add(XmlElement.Create('cf', 'urn:y')); E2.Add(E3);
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescNL(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescNL(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescNL(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add('a');
        E2.Add(XmlText.Create(''));
        E2.Add(XmlElement.Create('e'));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

    procedure Y_LescEmptyT(AsAdd: Boolean): Text
    begin
        exit(Finish(Run_Y_LescEmptyT(AsAdd), ',L1,'));
    end;

    [TryFunction]
    local procedure Run_Y_LescEmptyT(AsAdd: Boolean)
    begin
        Reset();
        E2 := XmlElement.Create('p');
        E2.Add(XmlText.Create(''));
        L1 := E2.GetChildNodes();
        if AsAdd then begin
            P := XmlElement.Create('n');
            HasP := true;
            P.Add(L1);
        end else begin
            P := XmlElement.Create('n', L1);
            HasP := true;
        end;
    end;

}

codeunit 72402 "LT Xml CreateVsAdd Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "LT Xml CreateVsAdd Cells";


    local procedure Check(Name: Text; Created: Text; Added: Text; Expected: Text)
    begin
        if Created = Added then
            Observer.Observe(Name, Created)
        else
            Observer.Observe(Name, Created + '|ADD=' + Added);
        Observer.Expect(Name, Expected);
    end;

    [Test]
    procedure Create_S_E1N()
    begin
        Check('S.E1N.-', Cells.S_E1N__(false), Cells.S_E1N__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 m="1" />\r\n</n>');
        Check('S.E1N.e', Cells.S_E1N_e(false), Cells.S_E1N_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 m="1" />\r\n</n>');
        Check('S.E1N.x', Cells.S_E1N_x(false), Cells.S_E1N_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 m="1" />x</n>');
        Check('S.E1N.El', Cells.S_E1N_El(false), Cells.S_E1N_El(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e3 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e3 m="1" />\r\n</n>');
        Check('S.E1N.Tx', Cells.S_E1N_Tx(false), Cells.S_E1N_Tx(true), 'ok|2/ET/No/<n>\r\n  <e1 />t3</n>|T3=t3|mut=2/ET/No/<n>\r\n  <e1 m="1" />MUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_E1A()
    begin
        Check('S.E1A.-', Cells.S_E1A__(false), Cells.S_E1A__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('S.E1A.e', Cells.S_E1A_e(false), Cells.S_E1A_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('S.E1A.x', Cells.S_E1A_x(false), Cells.S_E1A_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 />x</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('S.E1A.El', Cells.S_E1A_El(false), Cells.S_E1A_El(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e3 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <e3 m="1" />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('S.E1A.Tx', Cells.S_E1A_Tx(false), Cells.S_E1A_Tx(true), 'ok|2/ET/No/<n>\r\n  <e1 />t3</n>|T3=t3|mut=2/ET/No/<n>\r\n  <e1 />MUT</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_E1R()
    begin
        Check('S.E1R.-', Cells.S_E1R__(false), Cells.S_E1R__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 m="1" />\r\n</n>|Q=<q />');
        Check('S.E1R.e', Cells.S_E1R_e(false), Cells.S_E1R_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 m="1" />\r\n</n>|Q=<q />');
        Check('S.E1R.x', Cells.S_E1R_x(false), Cells.S_E1R_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 m="1" />x</n>|Q=<q />');
        Check('S.E1R.El', Cells.S_E1R_El(false), Cells.S_E1R_El(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e3 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e3 m="1" />\r\n</n>|Q=<q />');
        Check('S.E1R.Tx', Cells.S_E1R_Tx(false), Cells.S_E1R_Tx(true), 'ok|2/ET/No/<n>\r\n  <e1 />t3</n>|T3=t3|mut=2/ET/No/<n>\r\n  <e1 m="1" />MUT</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_E1D()
    begin
        Check('S.E1D.-', Cells.S_E1D__(false), Cells.S_E1D__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Check('S.E1D.e', Cells.S_E1D_e(false), Cells.S_E1D_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Check('S.E1D.x', Cells.S_E1D_x(false), Cells.S_E1D_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 />x</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Check('S.E1D.El', Cells.S_E1D_El(false), Cells.S_E1D_El(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e3 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <e3 m="1" />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Check('S.E1D.Tx', Cells.S_E1D_Tx(false), Cells.S_E1D_Tx(true), 'ok|2/ET/No/<n>\r\n  <e1 />t3</n>|T3=t3|mut=2/ET/No/<n>\r\n  <e1 />MUT</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_T1N()
    begin
        Check('S.T1N.-', Cells.S_T1N__(false), Cells.S_T1N__(true), 'ok|1/T/No/<n>t1</n>|T1=t1|mut=1/T/No/<n>MUT</n>');
        Check('S.T1N.e', Cells.S_T1N_e(false), Cells.S_T1N_e(true), 'ok|1/T/No/<n>t1</n>|T1=t1|mut=1/T/No/<n>MUT</n>');
        Check('S.T1N.x', Cells.S_T1N_x(false), Cells.S_T1N_x(true), 'ok|1/T/No/<n>t1x</n>|T1=t1x|mut=1/T/No/<n>MUT</n>');
        Check('S.T1N.El', Cells.S_T1N_El(false), Cells.S_T1N_El(true), 'ok|2/TE/No/<n>t1<e3 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e3 m="1" /></n>');
        Check('S.T1N.Tx', Cells.S_T1N_Tx(false), Cells.S_T1N_Tx(true), 'ok|2/TT/No/<n>t1t3</n>|T1=t1|T3=t3|mut=2/TT/No/<n>MUTMUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_T1A()
    begin
        Check('S.T1A.-', Cells.S_T1A__(false), Cells.S_T1A__(true), 'ok|1/T/No/<n>t1</n>|T1=t1|mut=1/T/No/<n>t1</n>|Q=<q>MUT</q>');
        Check('S.T1A.e', Cells.S_T1A_e(false), Cells.S_T1A_e(true), 'ok|1/T/No/<n>t1</n>|T1=t1|mut=1/T/No/<n>t1</n>|Q=<q>MUT</q>');
        Check('S.T1A.x', Cells.S_T1A_x(false), Cells.S_T1A_x(true), 'ok|1/T/No/<n>t1x</n>|T1=t1|mut=1/T/No/<n>t1x</n>|Q=<q>MUT</q>');
        Check('S.T1A.El', Cells.S_T1A_El(false), Cells.S_T1A_El(true), 'ok|2/TE/No/<n>t1<e3 /></n>|T1=t1|mut=2/TE/No/<n>t1<e3 m="1" /></n>|Q=<q>MUT</q>');
        Check('S.T1A.Tx', Cells.S_T1A_Tx(false), Cells.S_T1A_Tx(true), 'ok|2/TT/No/<n>t1t3</n>|T1=t1|T3=t3|mut=2/TT/No/<n>t1MUT</n>|Q=<q>MUT</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_T1R()
    begin
        Check('S.T1R.-', Cells.S_T1R__(false), Cells.S_T1R__(true), 'ok|1/T/No/<n>t1</n>|T1=t1|mut=1/T/No/<n>MUT</n>|Q=<q />');
        Check('S.T1R.e', Cells.S_T1R_e(false), Cells.S_T1R_e(true), 'ok|1/T/No/<n>t1</n>|T1=t1|mut=1/T/No/<n>MUT</n>|Q=<q />');
        Check('S.T1R.x', Cells.S_T1R_x(false), Cells.S_T1R_x(true), 'ok|1/T/No/<n>t1x</n>|T1=t1x|mut=1/T/No/<n>MUT</n>|Q=<q />');
        Check('S.T1R.El', Cells.S_T1R_El(false), Cells.S_T1R_El(true), 'ok|2/TE/No/<n>t1<e3 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e3 m="1" /></n>|Q=<q />');
        Check('S.T1R.Tx', Cells.S_T1R_Tx(false), Cells.S_T1R_Tx(true), 'ok|2/TT/No/<n>t1t3</n>|T1=t1|T3=t3|mut=2/TT/No/<n>MUTMUT</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_M1N()
    begin
        Check('S.M1N.-', Cells.S_M1N__(false), Cells.S_M1N__(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--MUT-->\r\n</n>');
        Check('S.M1N.e', Cells.S_M1N_e(false), Cells.S_M1N_e(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--MUT-->\r\n</n>');
        Check('S.M1N.x', Cells.S_M1N_x(false), Cells.S_M1N_x(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->x</n>|mut=2/CT/No/<n>\r\n  <!--MUT-->x</n>');
        Check('S.M1N.El', Cells.S_M1N_El(false), Cells.S_M1N_El(true), 'ok|2/CE/No/<n>\r\n  <!--m1-->\r\n  <e3 />\r\n</n>|mut=2/CE/No/<n>\r\n  <!--MUT-->\r\n  <e3 m="1" />\r\n</n>');
        Check('S.M1N.Tx', Cells.S_M1N_Tx(false), Cells.S_M1N_Tx(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->t3</n>|T3=t3|mut=2/CT/No/<n>\r\n  <!--MUT-->MUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_M1A()
    begin
        Check('S.M1A.-', Cells.S_M1A__(false), Cells.S_M1A__(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--m1-->\r\n</n>|Q=<q>\r\n  <!--MUT-->\r\n</q>');
        Check('S.M1A.e', Cells.S_M1A_e(false), Cells.S_M1A_e(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--m1-->\r\n</n>|Q=<q>\r\n  <!--MUT-->\r\n</q>');
        Check('S.M1A.x', Cells.S_M1A_x(false), Cells.S_M1A_x(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->x</n>|mut=2/CT/No/<n>\r\n  <!--m1-->x</n>|Q=<q>\r\n  <!--MUT-->\r\n</q>');
        Check('S.M1A.El', Cells.S_M1A_El(false), Cells.S_M1A_El(true), 'ok|2/CE/No/<n>\r\n  <!--m1-->\r\n  <e3 />\r\n</n>|mut=2/CE/No/<n>\r\n  <!--m1-->\r\n  <e3 m="1" />\r\n</n>|Q=<q>\r\n  <!--MUT-->\r\n</q>');
        Check('S.M1A.Tx', Cells.S_M1A_Tx(false), Cells.S_M1A_Tx(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->t3</n>|T3=t3|mut=2/CT/No/<n>\r\n  <!--m1-->MUT</n>|Q=<q>\r\n  <!--MUT-->\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_M1R()
    begin
        Check('S.M1R.-', Cells.S_M1R__(false), Cells.S_M1R__(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--MUT-->\r\n</n>|Q=<q />');
        Check('S.M1R.e', Cells.S_M1R_e(false), Cells.S_M1R_e(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--MUT-->\r\n</n>|Q=<q />');
        Check('S.M1R.x', Cells.S_M1R_x(false), Cells.S_M1R_x(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->x</n>|mut=2/CT/No/<n>\r\n  <!--MUT-->x</n>|Q=<q />');
        Check('S.M1R.El', Cells.S_M1R_El(false), Cells.S_M1R_El(true), 'ok|2/CE/No/<n>\r\n  <!--m1-->\r\n  <e3 />\r\n</n>|mut=2/CE/No/<n>\r\n  <!--MUT-->\r\n  <e3 m="1" />\r\n</n>|Q=<q />');
        Check('S.M1R.Tx', Cells.S_M1R_Tx(false), Cells.S_M1R_Tx(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->t3</n>|T3=t3|mut=2/CT/No/<n>\r\n  <!--MUT-->MUT</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_D1N()
    begin
        Check('S.D1N.-', Cells.S_D1N__(false), Cells.S_D1N__(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[MUT]]></n>');
        Check('S.D1N.e', Cells.S_D1N_e(false), Cells.S_D1N_e(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[MUT]]></n>');
        Check('S.D1N.x', Cells.S_D1N_x(false), Cells.S_D1N_x(true), 'ok|2/DT/No/<n><![CDATA[d1]]>x</n>|mut=2/DT/No/<n><![CDATA[MUT]]>x</n>');
        Check('S.D1N.El', Cells.S_D1N_El(false), Cells.S_D1N_El(true), 'ok|2/DE/No/<n><![CDATA[d1]]><e3 /></n>|mut=2/DE/No/<n><![CDATA[MUT]]><e3 m="1" /></n>');
        Check('S.D1N.Tx', Cells.S_D1N_Tx(false), Cells.S_D1N_Tx(true), 'ok|2/DT/No/<n><![CDATA[d1]]>t3</n>|T3=t3|mut=2/DT/No/<n><![CDATA[MUT]]>MUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_D1A()
    begin
        Check('S.D1A.-', Cells.S_D1A__(false), Cells.S_D1A__(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[d1]]></n>|Q=<q><![CDATA[MUT]]></q>');
        Check('S.D1A.e', Cells.S_D1A_e(false), Cells.S_D1A_e(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[d1]]></n>|Q=<q><![CDATA[MUT]]></q>');
        Check('S.D1A.x', Cells.S_D1A_x(false), Cells.S_D1A_x(true), 'ok|2/DT/No/<n><![CDATA[d1]]>x</n>|mut=2/DT/No/<n><![CDATA[d1]]>x</n>|Q=<q><![CDATA[MUT]]></q>');
        Check('S.D1A.El', Cells.S_D1A_El(false), Cells.S_D1A_El(true), 'ok|2/DE/No/<n><![CDATA[d1]]><e3 /></n>|mut=2/DE/No/<n><![CDATA[d1]]><e3 m="1" /></n>|Q=<q><![CDATA[MUT]]></q>');
        Check('S.D1A.Tx', Cells.S_D1A_Tx(false), Cells.S_D1A_Tx(true), 'ok|2/DT/No/<n><![CDATA[d1]]>t3</n>|T3=t3|mut=2/DT/No/<n><![CDATA[d1]]>MUT</n>|Q=<q><![CDATA[MUT]]></q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_D1R()
    begin
        Check('S.D1R.-', Cells.S_D1R__(false), Cells.S_D1R__(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[MUT]]></n>|Q=<q />');
        Check('S.D1R.e', Cells.S_D1R_e(false), Cells.S_D1R_e(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[MUT]]></n>|Q=<q />');
        Check('S.D1R.x', Cells.S_D1R_x(false), Cells.S_D1R_x(true), 'ok|2/DT/No/<n><![CDATA[d1]]>x</n>|mut=2/DT/No/<n><![CDATA[MUT]]>x</n>|Q=<q />');
        Check('S.D1R.El', Cells.S_D1R_El(false), Cells.S_D1R_El(true), 'ok|2/DE/No/<n><![CDATA[d1]]><e3 /></n>|mut=2/DE/No/<n><![CDATA[MUT]]><e3 m="1" /></n>|Q=<q />');
        Check('S.D1R.Tx', Cells.S_D1R_Tx(false), Cells.S_D1R_Tx(true), 'ok|2/DT/No/<n><![CDATA[d1]]>t3</n>|T3=t3|mut=2/DT/No/<n><![CDATA[MUT]]>MUT</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_I1N()
    begin
        Check('S.I1N.-', Cells.S_I1N__(false), Cells.S_I1N__(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 MUT?>\r\n</n>');
        Check('S.I1N.e', Cells.S_I1N_e(false), Cells.S_I1N_e(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 MUT?>\r\n</n>');
        Check('S.I1N.x', Cells.S_I1N_x(false), Cells.S_I1N_x(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>x</n>|mut=2/PT/No/<n>\r\n  <?i1 MUT?>x</n>');
        Check('S.I1N.El', Cells.S_I1N_El(false), Cells.S_I1N_El(true), 'ok|2/PE/No/<n>\r\n  <?i1 dd?>\r\n  <e3 />\r\n</n>|mut=2/PE/No/<n>\r\n  <?i1 MUT?>\r\n  <e3 m="1" />\r\n</n>');
        Check('S.I1N.Tx', Cells.S_I1N_Tx(false), Cells.S_I1N_Tx(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>t3</n>|T3=t3|mut=2/PT/No/<n>\r\n  <?i1 MUT?>MUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_I1A()
    begin
        Check('S.I1A.-', Cells.S_I1A__(false), Cells.S_I1A__(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|Q=<q>\r\n  <?i1 MUT?>\r\n</q>');
        Check('S.I1A.e', Cells.S_I1A_e(false), Cells.S_I1A_e(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|Q=<q>\r\n  <?i1 MUT?>\r\n</q>');
        Check('S.I1A.x', Cells.S_I1A_x(false), Cells.S_I1A_x(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>x</n>|mut=2/PT/No/<n>\r\n  <?i1 dd?>x</n>|Q=<q>\r\n  <?i1 MUT?>\r\n</q>');
        Check('S.I1A.El', Cells.S_I1A_El(false), Cells.S_I1A_El(true), 'ok|2/PE/No/<n>\r\n  <?i1 dd?>\r\n  <e3 />\r\n</n>|mut=2/PE/No/<n>\r\n  <?i1 dd?>\r\n  <e3 m="1" />\r\n</n>|Q=<q>\r\n  <?i1 MUT?>\r\n</q>');
        Check('S.I1A.Tx', Cells.S_I1A_Tx(false), Cells.S_I1A_Tx(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>t3</n>|T3=t3|mut=2/PT/No/<n>\r\n  <?i1 dd?>MUT</n>|Q=<q>\r\n  <?i1 MUT?>\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_I1R()
    begin
        Check('S.I1R.-', Cells.S_I1R__(false), Cells.S_I1R__(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 MUT?>\r\n</n>|Q=<q />');
        Check('S.I1R.e', Cells.S_I1R_e(false), Cells.S_I1R_e(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 MUT?>\r\n</n>|Q=<q />');
        Check('S.I1R.x', Cells.S_I1R_x(false), Cells.S_I1R_x(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>x</n>|mut=2/PT/No/<n>\r\n  <?i1 MUT?>x</n>|Q=<q />');
        Check('S.I1R.El', Cells.S_I1R_El(false), Cells.S_I1R_El(true), 'ok|2/PE/No/<n>\r\n  <?i1 dd?>\r\n  <e3 />\r\n</n>|mut=2/PE/No/<n>\r\n  <?i1 MUT?>\r\n  <e3 m="1" />\r\n</n>|Q=<q />');
        Check('S.I1R.Tx', Cells.S_I1R_Tx(false), Cells.S_I1R_Tx(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>t3</n>|T3=t3|mut=2/PT/No/<n>\r\n  <?i1 MUT?>MUT</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_A1N()
    begin
        Check('S.A1N.-', Cells.S_A1N__(false), Cells.S_A1N__(true), 'ok|0//Yes/<n a1="v" />|mut=0//Yes/<n a1="MUT" />');
        Check('S.A1N.e', Cells.S_A1N_e(false), Cells.S_A1N_e(true), 'ok|0//No/<n a1="v"></n>|mut=0//No/<n a1="MUT"></n>');
        Check('S.A1N.x', Cells.S_A1N_x(false), Cells.S_A1N_x(true), 'ok|1/T/No/<n a1="v">x</n>|mut=1/T/No/<n a1="MUT">x</n>');
        Check('S.A1N.El', Cells.S_A1N_El(false), Cells.S_A1N_El(true), 'ok|1/E/No/<n a1="v">\r\n  <e3 />\r\n</n>|mut=1/E/No/<n a1="MUT">\r\n  <e3 m="1" />\r\n</n>');
        Check('S.A1N.Tx', Cells.S_A1N_Tx(false), Cells.S_A1N_Tx(true), 'ok|1/T/No/<n a1="v">t3</n>|T3=t3|mut=1/T/No/<n a1="MUT">MUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_A1A()
    begin
        Check('S.A1A.-', Cells.S_A1A__(false), Cells.S_A1A__(true), 'ok|0//Yes/<n a1="v" />|mut=0//Yes/<n a1="v" />|Q=<q a1="MUT" />');
        Check('S.A1A.e', Cells.S_A1A_e(false), Cells.S_A1A_e(true), 'ok|0//No/<n a1="v"></n>|mut=0//No/<n a1="v"></n>|Q=<q a1="MUT" />');
        Check('S.A1A.x', Cells.S_A1A_x(false), Cells.S_A1A_x(true), 'ok|1/T/No/<n a1="v">x</n>|mut=1/T/No/<n a1="v">x</n>|Q=<q a1="MUT" />');
        Check('S.A1A.El', Cells.S_A1A_El(false), Cells.S_A1A_El(true), 'ok|1/E/No/<n a1="v">\r\n  <e3 />\r\n</n>|mut=1/E/No/<n a1="v">\r\n  <e3 m="1" />\r\n</n>|Q=<q a1="MUT" />');
        Check('S.A1A.Tx', Cells.S_A1A_Tx(false), Cells.S_A1A_Tx(true), 'ok|1/T/No/<n a1="v">t3</n>|T3=t3|mut=1/T/No/<n a1="v">MUT</n>|Q=<q a1="MUT" />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_A1R()
    begin
        Check('S.A1R.-', Cells.S_A1R__(false), Cells.S_A1R__(true), 'ok|0//Yes/<n a1="v" />|mut=0//Yes/<n a1="MUT" />|Q=<q />');
        Check('S.A1R.e', Cells.S_A1R_e(false), Cells.S_A1R_e(true), 'ok|0//No/<n a1="v"></n>|mut=0//No/<n a1="MUT"></n>|Q=<q />');
        Check('S.A1R.x', Cells.S_A1R_x(false), Cells.S_A1R_x(true), 'ok|1/T/No/<n a1="v">x</n>|mut=1/T/No/<n a1="MUT">x</n>|Q=<q />');
        Check('S.A1R.El', Cells.S_A1R_El(false), Cells.S_A1R_El(true), 'ok|1/E/No/<n a1="v">\r\n  <e3 />\r\n</n>|mut=1/E/No/<n a1="MUT">\r\n  <e3 m="1" />\r\n</n>|Q=<q />');
        Check('S.A1R.Tx', Cells.S_A1R_Tx(false), Cells.S_A1R_Tx(true), 'ok|1/T/No/<n a1="v">t3</n>|T3=t3|mut=1/T/No/<n a1="MUT">MUT</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_NEN()
    begin
        Check('S.NEN.-', Cells.S_NEN__(false), Cells.S_NEN__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>');
        Check('S.NEN.e', Cells.S_NEN_e(false), Cells.S_NEN_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>');
        Check('S.NEN.x', Cells.S_NEN_x(false), Cells.S_NEN_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 />x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_NEA()
    begin
        Check('S.NEA.-', Cells.S_NEA__(false), Cells.S_NEA__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 />\r\n</q>');
        Check('S.NEA.e', Cells.S_NEA_e(false), Cells.S_NEA_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 />\r\n</q>');
        Check('S.NEA.x', Cells.S_NEA_x(false), Cells.S_NEA_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 />x</n>|Q=<q>\r\n  <e1 />\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_NER()
    begin
        Check('S.NER.-', Cells.S_NER__(false), Cells.S_NER__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Q=<q />');
        Check('S.NER.e', Cells.S_NER_e(false), Cells.S_NER_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Q=<q />');
        Check('S.NER.x', Cells.S_NER_x(false), Cells.S_NER_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 />x</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_NED()
    begin
        Check('S.NED.-', Cells.S_NED__(false), Cells.S_NED__(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 />');
        Check('S.NED.e', Cells.S_NED_e(false), Cells.S_NED_e(true), 'ok|1/E/No/<n>\r\n  <e1 />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 />');
        Check('S.NED.x', Cells.S_NED_x(false), Cells.S_NED_x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|mut=2/ET/No/<n>\r\n  <e1 />x</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_NTN()
    begin
        Check('S.NTN.-', Cells.S_NTN__(false), Cells.S_NTN__(true), 'ok|1/T/No/<n>t1</n>|mut=1/T/No/<n>t1</n>');
        Check('S.NTN.e', Cells.S_NTN_e(false), Cells.S_NTN_e(true), 'ok|1/T/No/<n>t1</n>|mut=1/T/No/<n>t1</n>');
        Check('S.NTN.x', Cells.S_NTN_x(false), Cells.S_NTN_x(true), 'ok|1/T/No/<n>t1x</n>|mut=1/T/No/<n>t1x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_NTA()
    begin
        Check('S.NTA.-', Cells.S_NTA__(false), Cells.S_NTA__(true), 'ok|1/T/No/<n>t1</n>|mut=1/T/No/<n>t1</n>|Q=<q>t1</q>');
        Check('S.NTA.e', Cells.S_NTA_e(false), Cells.S_NTA_e(true), 'ok|1/T/No/<n>t1</n>|mut=1/T/No/<n>t1</n>|Q=<q>t1</q>');
        Check('S.NTA.x', Cells.S_NTA_x(false), Cells.S_NTA_x(true), 'ok|1/T/No/<n>t1x</n>|mut=1/T/No/<n>t1x</n>|Q=<q>t1</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_NTR()
    begin
        Check('S.NTR.-', Cells.S_NTR__(false), Cells.S_NTR__(true), 'ok|1/T/No/<n>t1</n>|mut=1/T/No/<n>t1</n>|Q=<q />');
        Check('S.NTR.e', Cells.S_NTR_e(false), Cells.S_NTR_e(true), 'ok|1/T/No/<n>t1</n>|mut=1/T/No/<n>t1</n>|Q=<q />');
        Check('S.NTR.x', Cells.S_NTR_x(false), Cells.S_NTR_x(true), 'ok|1/T/No/<n>t1x</n>|mut=1/T/No/<n>t1x</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_L0N()
    begin
        Check('S.L0N.-', Cells.S_L0N__(false), Cells.S_L0N__(false), 'ok|0//Yes/<n />|LW=|mut=0//Yes/<n />');
        Check('S.L0N.e', Cells.S_L0N_e(false), Cells.S_L0N_e(false), 'ok|0//No/<n></n>|LW=|mut=0//No/<n></n>');
        Check('S.L0N.x', Cells.S_L0N_x(false), Cells.S_L0N_x(false), 'ok|1/T/No/<n>x</n>|LW=|mut=1/T/No/<n>x</n>');
        Check('S.L0N.El', Cells.S_L0N_El(false), Cells.S_L0N_El(false), 'ok|1/E/No/<n>\r\n  <e3 />\r\n</n>|LW=|mut=1/E/No/<n>\r\n  <e3 m="1" />\r\n</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_L0A()
    begin
        Check('S.L0A.-', Cells.S_L0A__(false), Cells.S_L0A__(false), 'ok|0//Yes/<n />|LW=|mut=0//Yes/<n />|Q=<q>\r\n  <e2 />\r\n</q>');
        Check('S.L0A.e', Cells.S_L0A_e(false), Cells.S_L0A_e(false), 'ok|0//No/<n></n>|LW=|mut=0//No/<n></n>|Q=<q>\r\n  <e2 />\r\n</q>');
        Check('S.L0A.x', Cells.S_L0A_x(false), Cells.S_L0A_x(false), 'ok|1/T/No/<n>x</n>|LW=|mut=1/T/No/<n>x</n>|Q=<q>\r\n  <e2 />\r\n</q>');
        Check('S.L0A.El', Cells.S_L0A_El(false), Cells.S_L0A_El(false), 'ok|1/E/No/<n>\r\n  <e3 />\r\n</n>|LW=|mut=1/E/No/<n>\r\n  <e3 m="1" />\r\n</n>|Q=<q>\r\n  <e2 />\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_L2N()
    begin
        Check('S.L2N.-', Cells.S_L2N__(false), Cells.S_L2N__(false), 'ok|1/T/No/<n>c&lt;ce /&gt;</n>|LW=[c][<ce />]|mut=1/T/No/<n>c&lt;ce /&gt;</n>');
        Check('S.L2N.e', Cells.S_L2N_e(false), Cells.S_L2N_e(false), 'ok|1/T/No/<n>c&lt;ce /&gt;</n>|LW=[c][<ce />]|mut=1/T/No/<n>c&lt;ce /&gt;</n>');
        Check('S.L2N.x', Cells.S_L2N_x(false), Cells.S_L2N_x(false), 'ok|1/T/No/<n>c&lt;ce /&gt;x</n>|LW=[c][<ce />]|mut=1/T/No/<n>c&lt;ce /&gt;x</n>');
        Check('S.L2N.El', Cells.S_L2N_El(false), Cells.S_L2N_El(false), 'ok|2/TE/No/<n>c&lt;ce /&gt;<e3 /></n>|LW=[c][<ce />]|mut=2/TE/No/<n>c&lt;ce /&gt;<e3 m="1" /></n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_S_L2A()
    begin
        Check('S.L2A.-', Cells.S_L2A__(false), Cells.S_L2A__(false), 'ok|1/T/No/<n>c&lt;ce /&gt;</n>|LW=[c][<ce />]|mut=1/T/No/<n>c&lt;ce /&gt;</n>|Q=<q>\r\n  <e2>c<ce /></e2>\r\n</q>');
        Check('S.L2A.e', Cells.S_L2A_e(false), Cells.S_L2A_e(false), 'ok|1/T/No/<n>c&lt;ce /&gt;</n>|LW=[c][<ce />]|mut=1/T/No/<n>c&lt;ce /&gt;</n>|Q=<q>\r\n  <e2>c<ce /></e2>\r\n</q>');
        Check('S.L2A.x', Cells.S_L2A_x(false), Cells.S_L2A_x(false), 'ok|1/T/No/<n>c&lt;ce /&gt;x</n>|LW=[c][<ce />]|mut=1/T/No/<n>c&lt;ce /&gt;x</n>|Q=<q>\r\n  <e2>c<ce /></e2>\r\n</q>');
        Check('S.L2A.El', Cells.S_L2A_El(false), Cells.S_L2A_El(false), 'ok|2/TE/No/<n>c&lt;ce /&gt;<e3 /></n>|LW=[c][<ce />]|mut=2/TE/No/<n>c&lt;ce /&gt;<e3 m="1" /></n>|Q=<q>\r\n  <e2>c<ce /></e2>\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_E1N_1()
    begin
        Check('B.E1N.E2N', Cells.B_E1N_E2N(false), Cells.B_E1N_E2N(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n</n>');
        Check('B.E1N.E2A', Cells.B_E1N_E2A(false), Cells.B_E1N_E2A(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 />\r\n</n>|Q=<q>\r\n  <e2 m="1" />\r\n</q>');
        Check('B.E1N.E2R', Cells.B_E1N_E2R(false), Cells.B_E1N_E2R(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n</n>|Q=<q />');
        Check('B.E1N.E2D', Cells.B_E1N_E2D(false), Cells.B_E1N_E2D(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e2 m="1" />');
        Check('B.E1N.T2N', Cells.B_E1N_T2N(false), Cells.B_E1N_T2N(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 m="1" />MUT</n>');
        Check('B.E1N.T2A', Cells.B_E1N_T2A(false), Cells.B_E1N_T2A(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 m="1" />t2</n>|Q=<q>MUT</q>');
        Check('B.E1N.T2R', Cells.B_E1N_T2R(false), Cells.B_E1N_T2R(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 m="1" />MUT</n>|Q=<q />');
        Check('B.E1N.M1N', Cells.B_E1N_M1N(false), Cells.B_E1N_M1N(true), 'ok|2/EC/No/<n>\r\n  <e1 />\r\n  <!--m1-->\r\n</n>|mut=2/EC/No/<n>\r\n  <e1 m="1" />\r\n  <!--MUT-->\r\n</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_E1N_2()
    begin
        Check('B.E1N.M1A', Cells.B_E1N_M1A(false), Cells.B_E1N_M1A(true), 'ok|2/EC/No/<n>\r\n  <e1 />\r\n  <!--m1-->\r\n</n>|mut=2/EC/No/<n>\r\n  <e1 m="1" />\r\n  <!--m1-->\r\n</n>|Q=<q>\r\n  <!--MUT-->\r\n</q>');
        Check('B.E1N.M1R', Cells.B_E1N_M1R(false), Cells.B_E1N_M1R(true), 'ok|2/EC/No/<n>\r\n  <e1 />\r\n  <!--m1-->\r\n</n>|mut=2/EC/No/<n>\r\n  <e1 m="1" />\r\n  <!--MUT-->\r\n</n>|Q=<q />');
        Check('B.E1N.D1N', Cells.B_E1N_D1N(false), Cells.B_E1N_D1N(true), 'ok|2/ED/No/<n>\r\n  <e1 /><![CDATA[d1]]></n>|mut=2/ED/No/<n>\r\n  <e1 m="1" /><![CDATA[MUT]]></n>');
        Check('B.E1N.D1A', Cells.B_E1N_D1A(false), Cells.B_E1N_D1A(true), 'ok|2/ED/No/<n>\r\n  <e1 /><![CDATA[d1]]></n>|mut=2/ED/No/<n>\r\n  <e1 m="1" /><![CDATA[d1]]></n>|Q=<q><![CDATA[MUT]]></q>');
        Check('B.E1N.D1R', Cells.B_E1N_D1R(false), Cells.B_E1N_D1R(true), 'ok|2/ED/No/<n>\r\n  <e1 /><![CDATA[d1]]></n>|mut=2/ED/No/<n>\r\n  <e1 m="1" /><![CDATA[MUT]]></n>|Q=<q />');
        Check('B.E1N.I1N', Cells.B_E1N_I1N(false), Cells.B_E1N_I1N(true), 'ok|2/EP/No/<n>\r\n  <e1 />\r\n  <?i1 dd?>\r\n</n>|mut=2/EP/No/<n>\r\n  <e1 m="1" />\r\n  <?i1 MUT?>\r\n</n>');
        Check('B.E1N.I1A', Cells.B_E1N_I1A(false), Cells.B_E1N_I1A(true), 'ok|2/EP/No/<n>\r\n  <e1 />\r\n  <?i1 dd?>\r\n</n>|mut=2/EP/No/<n>\r\n  <e1 m="1" />\r\n  <?i1 dd?>\r\n</n>|Q=<q>\r\n  <?i1 MUT?>\r\n</q>');
        Check('B.E1N.I1R', Cells.B_E1N_I1R(false), Cells.B_E1N_I1R(true), 'ok|2/EP/No/<n>\r\n  <e1 />\r\n  <?i1 dd?>\r\n</n>|mut=2/EP/No/<n>\r\n  <e1 m="1" />\r\n  <?i1 MUT?>\r\n</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_E1N_3()
    begin
        Check('B.E1N.A1N', Cells.B_E1N_A1N(false), Cells.B_E1N_A1N(true), 'ok|1/E/No/<n a1="v">\r\n  <e1 />\r\n</n>|mut=1/E/No/<n a1="MUT">\r\n  <e1 m="1" />\r\n</n>');
        Check('B.E1N.A1A', Cells.B_E1N_A1A(false), Cells.B_E1N_A1A(true), 'ok|1/E/No/<n a1="v">\r\n  <e1 />\r\n</n>|mut=1/E/No/<n a1="v">\r\n  <e1 m="1" />\r\n</n>|Q=<q a1="MUT" />');
        Check('B.E1N.A1R', Cells.B_E1N_A1R(false), Cells.B_E1N_A1R(true), 'ok|1/E/No/<n a1="v">\r\n  <e1 />\r\n</n>|mut=1/E/No/<n a1="MUT">\r\n  <e1 m="1" />\r\n</n>|Q=<q />');
        Check('B.E1N.same', Cells.B_E1N_same(false), Cells.B_E1N_same(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e1 />\r\n</n>');
        Check('B.E1N.same3', Cells.B_E1N_same3(false), Cells.B_E1N_same3(true), 'ok|3/EEE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=3/EEE/No/<n>\r\n  <e1 m="1" />\r\n  <e1 />\r\n  <e1 />\r\n</n>');
        Check('B.E1N.sameX', Cells.B_E1N_sameX(false), Cells.B_E1N_sameX(true), 'ok|3/ETE/No/<n>\r\n  <e1 />x<e1 /></n>|mut=3/ETE/No/<n>\r\n  <e1 m="1" />x<e1 /></n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_E1A()
    begin
        Check('B.E1A.E2N', Cells.B_E1A_E2N(false), Cells.B_E1A_E2N(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <e2 m="1" />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('B.E1A.E2A', Cells.B_E1A_E2A(false), Cells.B_E1A_E2A(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n</q>');
        Check('B.E1A.T2N', Cells.B_E1A_T2N(false), Cells.B_E1A_T2N(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 />MUT</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('B.E1A.T2A', Cells.B_E1A_T2A(false), Cells.B_E1A_T2A(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 />t2</n>|Q=<q>\r\n  <e1 m="1" />MUT</q>');
        Check('B.E1A.same', Cells.B_E1A_same(false), Cells.B_E1A_same(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('B.E1A.same3', Cells.B_E1A_same3(false), Cells.B_E1A_same3(true), 'ok|3/EEE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=3/EEE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('B.E1A.sameX', Cells.B_E1A_sameX(false), Cells.B_E1A_sameX(true), 'ok|3/ETE/No/<n>\r\n  <e1 />x<e1 /></n>|mut=3/ETE/No/<n>\r\n  <e1 />x<e1 /></n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_E1R()
    begin
        Check('B.E1R.E2N', Cells.B_E1R_E2N(false), Cells.B_E1R_E2N(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n</n>|Q=<q />');
        Check('B.E1R.E2A', Cells.B_E1R_E2A(false), Cells.B_E1R_E2A(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 />\r\n</n>|Q=<q>\r\n  <e2 m="1" />\r\n</q>');
        Check('B.E1R.T2N', Cells.B_E1R_T2N(false), Cells.B_E1R_T2N(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 m="1" />MUT</n>|Q=<q />');
        Check('B.E1R.T2A', Cells.B_E1R_T2A(false), Cells.B_E1R_T2A(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 m="1" />t2</n>|Q=<q>MUT</q>');
        Check('B.E1R.same', Cells.B_E1R_same(false), Cells.B_E1R_same(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e1 />\r\n</n>|Q=<q />');
        Check('B.E1R.same3', Cells.B_E1R_same3(false), Cells.B_E1R_same3(true), 'ok|3/EEE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=3/EEE/No/<n>\r\n  <e1 m="1" />\r\n  <e1 />\r\n  <e1 />\r\n</n>|Q=<q />');
        Check('B.E1R.sameX', Cells.B_E1R_sameX(false), Cells.B_E1R_sameX(true), 'ok|3/ETE/No/<n>\r\n  <e1 />x<e1 /></n>|mut=3/ETE/No/<n>\r\n  <e1 m="1" />x<e1 /></n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_E1D()
    begin
        Check('B.E1D.same', Cells.B_E1D_same(false), Cells.B_E1D_same(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Check('B.E1D.same3', Cells.B_E1D_same3(false), Cells.B_E1D_same3(true), 'ok|3/EEE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n  <e1 />\r\n</n>|mut=3/EEE/No/<n>\r\n  <e1 />\r\n  <e1 />\r\n  <e1 />\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Check('B.E1D.sameX', Cells.B_E1D_sameX(false), Cells.B_E1D_sameX(true), 'ok|3/ETE/No/<n>\r\n  <e1 />x<e1 /></n>|mut=3/ETE/No/<n>\r\n  <e1 />x<e1 /></n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1" />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_T1N_1()
    begin
        Check('B.T1N.E2N', Cells.B_T1N_E2N(false), Cells.B_T1N_E2N(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 m="1" /></n>');
        Check('B.T1N.E2A', Cells.B_T1N_E2A(false), Cells.B_T1N_E2A(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 /></n>|Q=<q>\r\n  <e2 m="1" />\r\n</q>');
        Check('B.T1N.E2R', Cells.B_T1N_E2R(false), Cells.B_T1N_E2R(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 m="1" /></n>|Q=<q />');
        Check('B.T1N.E2D', Cells.B_T1N_E2D(false), Cells.B_T1N_E2D(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 /></n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e2 m="1" />');
        Check('B.T1N.T2N', Cells.B_T1N_T2N(false), Cells.B_T1N_T2N(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|T2=t2|mut=2/TT/No/<n>MUTMUT</n>');
        Check('B.T1N.T2A', Cells.B_T1N_T2A(false), Cells.B_T1N_T2A(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|T2=t2|mut=2/TT/No/<n>MUTt2</n>|Q=<q>MUT</q>');
        Check('B.T1N.T2R', Cells.B_T1N_T2R(false), Cells.B_T1N_T2R(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|T2=t2|mut=2/TT/No/<n>MUTMUT</n>|Q=<q />');
        Check('B.T1N.M1N', Cells.B_T1N_M1N(false), Cells.B_T1N_M1N(true), 'ok|2/TC/No/<n>t1<!--m1--></n>|T1=t1|mut=2/TC/No/<n>MUT<!--MUT--></n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_T1N_2()
    begin
        Check('B.T1N.M1A', Cells.B_T1N_M1A(false), Cells.B_T1N_M1A(true), 'ok|2/TC/No/<n>t1<!--m1--></n>|T1=t1|mut=2/TC/No/<n>MUT<!--m1--></n>|Q=<q>\r\n  <!--MUT-->\r\n</q>');
        Check('B.T1N.M1R', Cells.B_T1N_M1R(false), Cells.B_T1N_M1R(true), 'ok|2/TC/No/<n>t1<!--m1--></n>|T1=t1|mut=2/TC/No/<n>MUT<!--MUT--></n>|Q=<q />');
        Check('B.T1N.D1N', Cells.B_T1N_D1N(false), Cells.B_T1N_D1N(true), 'ok|2/TD/No/<n>t1<![CDATA[d1]]></n>|T1=t1|mut=2/TD/No/<n>MUT<![CDATA[MUT]]></n>');
        Check('B.T1N.D1A', Cells.B_T1N_D1A(false), Cells.B_T1N_D1A(true), 'ok|2/TD/No/<n>t1<![CDATA[d1]]></n>|T1=t1|mut=2/TD/No/<n>MUT<![CDATA[d1]]></n>|Q=<q><![CDATA[MUT]]></q>');
        Check('B.T1N.D1R', Cells.B_T1N_D1R(false), Cells.B_T1N_D1R(true), 'ok|2/TD/No/<n>t1<![CDATA[d1]]></n>|T1=t1|mut=2/TD/No/<n>MUT<![CDATA[MUT]]></n>|Q=<q />');
        Check('B.T1N.I1N', Cells.B_T1N_I1N(false), Cells.B_T1N_I1N(true), 'ok|2/TP/No/<n>t1<?i1 dd?></n>|T1=t1|mut=2/TP/No/<n>MUT<?i1 MUT?></n>');
        Check('B.T1N.I1A', Cells.B_T1N_I1A(false), Cells.B_T1N_I1A(true), 'ok|2/TP/No/<n>t1<?i1 dd?></n>|T1=t1|mut=2/TP/No/<n>MUT<?i1 dd?></n>|Q=<q>\r\n  <?i1 MUT?>\r\n</q>');
        Check('B.T1N.I1R', Cells.B_T1N_I1R(false), Cells.B_T1N_I1R(true), 'ok|2/TP/No/<n>t1<?i1 dd?></n>|T1=t1|mut=2/TP/No/<n>MUT<?i1 MUT?></n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_T1N_3()
    begin
        Check('B.T1N.A1N', Cells.B_T1N_A1N(false), Cells.B_T1N_A1N(true), 'ok|1/T/No/<n a1="v">t1</n>|T1=t1|mut=1/T/No/<n a1="MUT">MUT</n>');
        Check('B.T1N.A1A', Cells.B_T1N_A1A(false), Cells.B_T1N_A1A(true), 'ok|1/T/No/<n a1="v">t1</n>|T1=t1|mut=1/T/No/<n a1="v">MUT</n>|Q=<q a1="MUT" />');
        Check('B.T1N.A1R', Cells.B_T1N_A1R(false), Cells.B_T1N_A1R(true), 'ok|1/T/No/<n a1="v">t1</n>|T1=t1|mut=1/T/No/<n a1="MUT">MUT</n>|Q=<q />');
        Check('B.T1N.same', Cells.B_T1N_same(false), Cells.B_T1N_same(true), 'ok|2/TT/No/<n>t1t1</n>|T1=t1|mut=2/TT/No/<n>MUTt1</n>');
        Check('B.T1N.same3', Cells.B_T1N_same3(false), Cells.B_T1N_same3(true), 'ok|3/TTT/No/<n>t1t1t1</n>|T1=t1|mut=3/TTT/No/<n>MUTt1t1</n>');
        Check('B.T1N.sameX', Cells.B_T1N_sameX(false), Cells.B_T1N_sameX(true), 'ok|2/TT/No/<n>t1xt1x</n>|T1=t1x|mut=2/TT/No/<n>MUTt1x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_T1A()
    begin
        Check('B.T1A.E2N', Cells.B_T1A_E2N(false), Cells.B_T1A_E2N(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>t1<e2 m="1" /></n>|Q=<q>MUT</q>');
        Check('B.T1A.E2A', Cells.B_T1A_E2A(false), Cells.B_T1A_E2A(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>t1<e2 /></n>|Q=<q>MUT<e2 m="1" /></q>');
        Check('B.T1A.T2N', Cells.B_T1A_T2N(false), Cells.B_T1A_T2N(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|T2=t2|mut=2/TT/No/<n>t1MUT</n>|Q=<q>MUT</q>');
        Check('B.T1A.T2A', Cells.B_T1A_T2A(false), Cells.B_T1A_T2A(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|T2=t2|mut=2/TT/No/<n>t1t2</n>|Q=<q>MUTMUT</q>');
        Check('B.T1A.same', Cells.B_T1A_same(false), Cells.B_T1A_same(true), 'ok|2/TT/No/<n>t1t1</n>|T1=t1|mut=2/TT/No/<n>t1t1</n>|Q=<q>MUT</q>');
        Check('B.T1A.same3', Cells.B_T1A_same3(false), Cells.B_T1A_same3(true), 'ok|3/TTT/No/<n>t1t1t1</n>|T1=t1|mut=3/TTT/No/<n>t1t1t1</n>|Q=<q>MUT</q>');
        Check('B.T1A.sameX', Cells.B_T1A_sameX(false), Cells.B_T1A_sameX(true), 'ok|2/TT/No/<n>t1xt1</n>|T1=t1|mut=2/TT/No/<n>t1xt1</n>|Q=<q>MUT</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_T1R()
    begin
        Check('B.T1R.E2N', Cells.B_T1R_E2N(false), Cells.B_T1R_E2N(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 m="1" /></n>|Q=<q />');
        Check('B.T1R.E2A', Cells.B_T1R_E2A(false), Cells.B_T1R_E2A(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 /></n>|Q=<q>\r\n  <e2 m="1" />\r\n</q>');
        Check('B.T1R.T2N', Cells.B_T1R_T2N(false), Cells.B_T1R_T2N(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|T2=t2|mut=2/TT/No/<n>MUTMUT</n>|Q=<q />');
        Check('B.T1R.T2A', Cells.B_T1R_T2A(false), Cells.B_T1R_T2A(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|T2=t2|mut=2/TT/No/<n>MUTt2</n>|Q=<q>MUT</q>');
        Check('B.T1R.same', Cells.B_T1R_same(false), Cells.B_T1R_same(true), 'ok|2/TT/No/<n>t1t1</n>|T1=t1|mut=2/TT/No/<n>MUTt1</n>|Q=<q />');
        Check('B.T1R.same3', Cells.B_T1R_same3(false), Cells.B_T1R_same3(true), 'ok|3/TTT/No/<n>t1t1t1</n>|T1=t1|mut=3/TTT/No/<n>MUTt1t1</n>|Q=<q />');
        Check('B.T1R.sameX', Cells.B_T1R_sameX(false), Cells.B_T1R_sameX(true), 'ok|2/TT/No/<n>t1xt1x</n>|T1=t1x|mut=2/TT/No/<n>MUTt1x</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_B_parent()
    begin
        Check('B.parent.child', Cells.B_parent_child(false), Cells.B_parent_child(true), 'ok|2/EE/No/<n>\r\n  <e1>\r\n    <k1 />\r\n  </e1>\r\n  <x />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1">\r\n    <k1 />\r\n  </e1>\r\n  <x m="1" />\r\n</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_T()
    begin
        Check('T.QE', Cells.T_QE(false), Cells.T_QE(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n</q>');
        Check('T.QEr', Cells.T_QEr(false), Cells.T_QEr(true), 'ok|2/EE/No/<n>\r\n  <e2 />\r\n  <e1 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e2 />\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n</q>');
        Check('T.QQ', Cells.T_QQ(false), Cells.T_QQ(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <q>\r\n    <e1 />\r\n  </q>\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 />\r\n  <q>\r\n    <e1 m="1" />\r\n  </q>\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('T.QQ2', Cells.T_QQ2(false), Cells.T_QQ2(true), 'ok|2/EE/No/<n>\r\n  <q>\r\n    <e1 />\r\n  </q>\r\n  <e1 />\r\n</n>|mut=2/EE/No/<n>\r\n  <q>\r\n    <e1 m="1" />\r\n  </q>\r\n  <e1 />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('T.QQ3', Cells.T_QQ3(false), Cells.T_QQ3(true), 'ok|3/EEE/No/<n>\r\n  <e1 />\r\n  <q>\r\n    <e1 />\r\n  </q>\r\n  <q>\r\n    <e1 />\r\n  </q>\r\n</n>|mut=3/EEE/No/<n>\r\n  <e1 />\r\n  <q>\r\n    <e1 m="1" />\r\n  </q>\r\n  <q>\r\n    <e1 />\r\n  </q>\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_C_1()
    begin
        Check('C.E3', Cells.C_E3(false), Cells.C_E3(true), 'ok|3/EEE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n  <e3 />\r\n</n>|mut=3/EEE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n  <e3 m="1" />\r\n</n>');
        Check('C.E3A', Cells.C_E3A(false), Cells.C_E3A(true), 'ok|3/EEE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n  <e3 />\r\n</n>|mut=3/EEE/No/<n>\r\n  <e1 />\r\n  <e2 m="1" />\r\n  <e3 m="1" />\r\n</n>|Q=<q>\r\n  <e1 m="1" />\r\n</q>');
        Check('C.T3', Cells.C_T3(false), Cells.C_T3(true), 'ok|3/TTT/No/<n>t1t2t3</n>|T1=t1|T2=t2|T3=t3|mut=3/TTT/No/<n>MUTMUTMUT</n>');
        Check('C.T3A', Cells.C_T3A(false), Cells.C_T3A(true), 'ok|3/TTT/No/<n>t1t2t3</n>|T1=t1|T2=t2|T3=t3|mut=3/TTT/No/<n>t1MUTMUT</n>|Q=<q>MUT</q>');
        Check('C.T2x', Cells.C_T2x(false), Cells.C_T2x(true), 'ok|2/TT/No/<n>t1xt2</n>|T1=t1x|T2=t2|mut=2/TT/No/<n>MUTMUT</n>');
        Check('C.Tx2', Cells.C_Tx2(false), Cells.C_Tx2(true), 'ok|3/TET/No/<n>t1<e2 />x</n>|T1=t1|mut=3/TET/No/<n>MUT<e2 m="1" />x</n>');
        Check('C.Txy', Cells.C_Txy(false), Cells.C_Txy(true), 'ok|1/T/No/<n>t1xy</n>|T1=t1xy|mut=1/T/No/<n>MUT</n>');
        Check('C.Exy', Cells.C_Exy(false), Cells.C_Exy(true), 'ok|3/ETT/No/<n>\r\n  <e1 />xyt2</n>|T2=t2|mut=3/ETT/No/<n>\r\n  <e1 m="1" />xyMUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_C_2()
    begin
        Check('C.ETE', Cells.C_ETE(false), Cells.C_ETE(true), 'ok|3/ETE/No/<n>\r\n  <e1 />t2<e3 /></n>|T2=t2|mut=3/ETE/No/<n>\r\n  <e1 m="1" />MUT<e3 m="1" /></n>');
        Check('C.EEEE', Cells.C_EEEE(false), Cells.C_EEEE(true), 'ok|4/EEEE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n  <e3 />\r\n  <e4 />\r\n</n>|mut=4/EEEE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 m="1" />\r\n  <e3 m="1" />\r\n  <e4 m="1" />\r\n</n>');
        Check('C.AEn', Cells.C_AEn(false), Cells.C_AEn(true), 'ok|2/ET/No/<n a1="v">\r\n  <e1 />t1</n>|T1=t1|mut=2/ET/No/<n a1="MUT">\r\n  <e1 m="1" />MUT</n>');
        Check('C.EAn', Cells.C_EAn(false), Cells.C_EAn(true), 'ok|1/E/No/<n a1="v">\r\n  <e1 />\r\n</n>|mut=1/E/No/<n a1="MUT">\r\n  <e1 m="1" />\r\n</n>');
        Check('C.EAT', Cells.C_EAT(false), Cells.C_EAT(true), 'ok|2/ET/No/<n a1="v">\r\n  <e1 />t1</n>|T1=t1|mut=2/ET/No/<n a1="MUT">\r\n  <e1 m="1" />MUT</n>');
        Check('C.AA', Cells.C_AA(false), Cells.C_AA(true), 'ok|0//Yes/<n a1="v" a2="v" />|mut=0//Yes/<n a1="MUT" a2="MUT" />');
        Check('C.AAs', Cells.C_AAs(false), Cells.C_AAs(true), 'ERR The requested operation cannot be performed in this context.|');
        Check('C.EAA', Cells.C_EAA(false), Cells.C_EAA(true), 'ok|1/E/No/<n a1="v" a2="v">\r\n  <e1 />\r\n</n>|mut=1/E/No/<n a1="MUT" a2="MUT">\r\n  <e1 m="1" />\r\n</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_C_3()
    begin
        Check('C.EMDI', Cells.C_EMDI(false), Cells.C_EMDI(true), 'ok|4/ECDP/No/<n>\r\n  <e1 />\r\n  <!--m1--><![CDATA[d1]]><?i1 dd?></n>|mut=4/ECDP/No/<n>\r\n  <e1 m="1" />\r\n  <!--MUT--><![CDATA[MUT]]><?i1 MUT?></n>');
        Check('C.TMD', Cells.C_TMD(false), Cells.C_TMD(true), 'ok|3/TCD/No/<n>t1<!--m1--><![CDATA[d1]]></n>|T1=t1|mut=3/TCD/No/<n>MUT<!--MUT--><![CDATA[MUT]]></n>');
        Check('C.NE', Cells.C_NE(false), Cells.C_NE(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 />\r\n</n>');
        Check('C.EN', Cells.C_EN(false), Cells.C_EN(true), 'ok|2/EE/No/<n>\r\n  <e2 />\r\n  <e1 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e2 />\r\n  <e1 m="1" />\r\n</n>');
        Check('C.EL', Cells.C_EL(false), Cells.C_EL(false), 'ok|2/ET/No/<n>\r\n  <e1 />c</n>|LW=[c]|mut=2/ET/No/<n>\r\n  <e1 m="1" />c</n>');
        Check('C.ELE', Cells.C_ELE(false), Cells.C_ELE(false), 'ok|3/ETE/No/<n>\r\n  <e1 />c<e3 /></n>|LW=[c]|mut=3/ETE/No/<n>\r\n  <e1 m="1" />c<e3 m="1" /></n>');
        Check('C.ELL', Cells.C_ELL(false), Cells.C_ELL(false), 'ok|2/ET/No/<n>\r\n  <e1 />cc</n>|LW=[c]|mut=2/ET/No/<n>\r\n  <e1 m="1" />cc</n>');
        Check('C.LL', Cells.C_LL(false), Cells.C_LL(false), 'ok|1/T/No/<n>cc</n>|LW=[c]|mut=1/T/No/<n>cc</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_C_4()
    begin
        Check('C.TL', Cells.C_TL(false), Cells.C_TL(false), 'ok|1/T/No/<n>t1c</n>|T1=t1c|LW=[c]|mut=1/T/No/<n>MUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_L_1()
    begin
        Check('L.el1', Cells.L_el1(false), Cells.L_el1(false), 'ok|1/T/No/<n>&lt;ce /&gt;</n>|LW=[<ce />]|mut=1/T/No/<n>&lt;ce /&gt;</n>');
        Check('L.el1x', Cells.L_el1x(false), Cells.L_el1x(false), 'ok|1/T/No/<n>&lt;ce /&gt;&lt;ce2 /&gt;z</n>|LW=[<ce />][<ce2 />][z]|mut=1/T/No/<n>&lt;ce /&gt;&lt;ce2 /&gt;z</n>');
        Check('L.el2', Cells.L_el2(false), Cells.L_el2(false), 'ok|1/T/No/<n>&lt;ce1 /&gt;&lt;ce2 /&gt;</n>|LW=[<ce1 />][<ce2 />]|mut=1/T/No/<n>&lt;ce1 /&gt;&lt;ce2 /&gt;</n>');
        Check('L.elat', Cells.L_elat(false), Cells.L_elat(false), 'ok|1/T/No/<n>&lt;ce z="1"&gt;in&lt;/ce&gt;</n>|LW=[<ce z="1">in</ce>]|mut=1/T/No/<n>&lt;ce z="1"&gt;in&lt;/ce&gt;</n>');
        Check('L.nest', Cells.L_nest(false), Cells.L_nest(false), 'ok|1/T/No/<n>&lt;ce&gt;\r\n  &lt;cf /&gt;\r\n  &lt;cg /&gt;\r\n&lt;/ce&gt;</n>|LW=[<ce>\r\n  <cf />\r\n  <cg />\r\n</ce>]|mut=1/T/No/<n>&lt;ce&gt;\r\n  &lt;cf /&gt;\r\n  &lt;cg /&gt;\r\n&lt;/ce&gt;</n>');
        Check('L.tx', Cells.L_tx(false), Cells.L_tx(false), 'ok|1/T/No/<n>c</n>|LW=[c]|mut=1/T/No/<n>c</n>');
        Check('L.cm', Cells.L_cm(false), Cells.L_cm(false), 'ok|1/T/No/<n>&lt;!--cm--&gt;</n>|LW=[<!--cm-->]|mut=1/T/No/<n>&lt;!--cm--&gt;</n>');
        Check('L.cd', Cells.L_cd(false), Cells.L_cd(false), 'ok|1/T/No/<n>&lt;![CDATA[cd]]&gt;</n>|LW=[<![CDATA[cd]]>]|mut=1/T/No/<n>&lt;![CDATA[cd]]&gt;</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_L_2()
    begin
        Check('L.pi', Cells.L_pi(false), Cells.L_pi(false), 'ok|1/T/No/<n>&lt;?pi dd?&gt;</n>|LW=[<?pi dd?>]|mut=1/T/No/<n>&lt;?pi dd?&gt;</n>');
        Check('L.txt2', Cells.L_txt2(false), Cells.L_txt2(false), 'ok|1/T/No/<n>a&lt;!--cm--&gt;b</n>|LW=[a][<!--cm-->][b]|mut=1/T/No/<n>a&lt;!--cm--&gt;b</n>');
        Check('L.selE', Cells.L_selE(false), Cells.L_selE(false), 'ok|1/T/No/<n>&lt;ce /&gt;&lt;ce /&gt;</n>|LW=[<ce />][<ce />]|mut=1/T/No/<n>&lt;ce /&gt;&lt;ce /&gt;</n>');
        Check('L.selEt', Cells.L_selEt(false), Cells.L_selEt(false), 'ok|1/T/No/<n>&lt;ce /&gt;</n>|LW=[<ce />]|mut=1/T/No/<n>&lt;ce /&gt;</n>');
        Check('L.selA', Cells.L_selA(false), Cells.L_selA(false), 'ok|1/T/No/<n>k="v"</n>|LW=[k="v"]|mut=1/T/No/<n>k="v"</n>');
        Check('L.selT', Cells.L_selT(false), Cells.L_selT(false), 'ok|1/T/No/<n>c</n>|LW=[c]|mut=1/T/No/<n>c</n>');
        Check('L.selNone', Cells.L_selNone(false), Cells.L_selNone(false), 'ok|0//Yes/<n />|LW=|mut=0//Yes/<n />');
        Check('L.desc', Cells.L_desc(false), Cells.L_desc(false), 'ok|1/T/No/<n>&lt;ce&gt;in&lt;/ce&gt;in</n>|LW=[<ce>in</ce>][in]|mut=1/T/No/<n>&lt;ce&gt;in&lt;/ce&gt;in</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_L_3()
    begin
        Check('L.empty', Cells.L_empty(false), Cells.L_empty(false), 'ok|0//Yes/<n />|LW=|mut=0//Yes/<n />');
        Check('L.LThenX', Cells.L_LThenX(false), Cells.L_LThenX(false), 'ok|1/T/No/<n>&lt;ce /&gt;x</n>|LW=[<ce />]|mut=1/T/No/<n>&lt;ce /&gt;x</n>');
        Check('L.LThenEmpty', Cells.L_LThenEmpty(false), Cells.L_LThenEmpty(false), 'ok|1/T/No/<n>&lt;ce /&gt;</n>|LW=[<ce />]|mut=1/T/No/<n>&lt;ce /&gt;</n>');
        Check('L.EmptyListEmpty', Cells.L_EmptyListEmpty(false), Cells.L_EmptyListEmpty(false), 'ok|0//No/<n></n>|LW=|mut=0//No/<n></n>');
        Check('L.EmptyListThenE', Cells.L_EmptyListThenE(false), Cells.L_EmptyListThenE(false), 'ok|1/E/No/<n>\r\n  <e3 />\r\n</n>|LW=|mut=1/E/No/<n>\r\n  <e3 m="1" />\r\n</n>');
        Check('L.doc', Cells.L_doc(false), Cells.L_doc(false), 'ok|1/T/No/<n>&lt;ce /&gt;</n>|LW=[<ce />]|mut=1/T/No/<n>&lt;ce /&gt;</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NMN()
    begin
        Check('X.NMN.-', Cells.X_NMN__(false), Cells.X_NMN__(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--m1-->\r\n</n>');
        Check('X.NMN.x', Cells.X_NMN_x(false), Cells.X_NMN_x(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->x</n>|mut=2/CT/No/<n>\r\n  <!--m1-->x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NMA()
    begin
        Check('X.NMA.-', Cells.X_NMA__(false), Cells.X_NMA__(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--m1-->\r\n</n>|Q=<q>\r\n  <!--m1-->\r\n</q>');
        Check('X.NMA.x', Cells.X_NMA_x(false), Cells.X_NMA_x(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->x</n>|mut=2/CT/No/<n>\r\n  <!--m1-->x</n>|Q=<q>\r\n  <!--m1-->\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NMR()
    begin
        Check('X.NMR.-', Cells.X_NMR__(false), Cells.X_NMR__(true), 'ok|1/C/No/<n>\r\n  <!--m1-->\r\n</n>|mut=1/C/No/<n>\r\n  <!--m1-->\r\n</n>|Q=<q />');
        Check('X.NMR.x', Cells.X_NMR_x(false), Cells.X_NMR_x(true), 'ok|2/CT/No/<n>\r\n  <!--m1-->x</n>|mut=2/CT/No/<n>\r\n  <!--m1-->x</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NDN()
    begin
        Check('X.NDN.-', Cells.X_NDN__(false), Cells.X_NDN__(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[d1]]></n>');
        Check('X.NDN.x', Cells.X_NDN_x(false), Cells.X_NDN_x(true), 'ok|2/DT/No/<n><![CDATA[d1]]>x</n>|mut=2/DT/No/<n><![CDATA[d1]]>x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NDA()
    begin
        Check('X.NDA.-', Cells.X_NDA__(false), Cells.X_NDA__(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[d1]]></n>|Q=<q><![CDATA[d1]]></q>');
        Check('X.NDA.x', Cells.X_NDA_x(false), Cells.X_NDA_x(true), 'ok|2/DT/No/<n><![CDATA[d1]]>x</n>|mut=2/DT/No/<n><![CDATA[d1]]>x</n>|Q=<q><![CDATA[d1]]></q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NDR()
    begin
        Check('X.NDR.-', Cells.X_NDR__(false), Cells.X_NDR__(true), 'ok|1/D/No/<n><![CDATA[d1]]></n>|mut=1/D/No/<n><![CDATA[d1]]></n>|Q=<q />');
        Check('X.NDR.x', Cells.X_NDR_x(false), Cells.X_NDR_x(true), 'ok|2/DT/No/<n><![CDATA[d1]]>x</n>|mut=2/DT/No/<n><![CDATA[d1]]>x</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NIN()
    begin
        Check('X.NIN.-', Cells.X_NIN__(false), Cells.X_NIN__(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>');
        Check('X.NIN.x', Cells.X_NIN_x(false), Cells.X_NIN_x(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>x</n>|mut=2/PT/No/<n>\r\n  <?i1 dd?>x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NIA()
    begin
        Check('X.NIA.-', Cells.X_NIA__(false), Cells.X_NIA__(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|Q=<q>\r\n  <?i1 dd?>\r\n</q>');
        Check('X.NIA.x', Cells.X_NIA_x(false), Cells.X_NIA_x(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>x</n>|mut=2/PT/No/<n>\r\n  <?i1 dd?>x</n>|Q=<q>\r\n  <?i1 dd?>\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NIR()
    begin
        Check('X.NIR.-', Cells.X_NIR__(false), Cells.X_NIR__(true), 'ok|1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|mut=1/P/No/<n>\r\n  <?i1 dd?>\r\n</n>|Q=<q />');
        Check('X.NIR.x', Cells.X_NIR_x(false), Cells.X_NIR_x(true), 'ok|2/PT/No/<n>\r\n  <?i1 dd?>x</n>|mut=2/PT/No/<n>\r\n  <?i1 dd?>x</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NAN()
    begin
        Check('X.NAN.-', Cells.X_NAN__(false), Cells.X_NAN__(true), 'ok|0//Yes/<n a1="v" />|mut=0//Yes/<n a1="v" />');
        Check('X.NAN.x', Cells.X_NAN_x(false), Cells.X_NAN_x(true), 'ok|1/T/No/<n a1="v">x</n>|mut=1/T/No/<n a1="v">x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NAA()
    begin
        Check('X.NAA.-', Cells.X_NAA__(false), Cells.X_NAA__(true), 'ok|0//Yes/<n a1="v" />|mut=0//Yes/<n a1="v" />|Q=<q a1="v" />');
        Check('X.NAA.x', Cells.X_NAA_x(false), Cells.X_NAA_x(true), 'ok|1/T/No/<n a1="v">x</n>|mut=1/T/No/<n a1="v">x</n>|Q=<q a1="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_NAR()
    begin
        Check('X.NAR.-', Cells.X_NAR__(false), Cells.X_NAR__(true), 'ok|0//Yes/<n a1="v" />|mut=0//Yes/<n a1="v" />|Q=<q />');
        Check('X.NAR.x', Cells.X_NAR_x(false), Cells.X_NAR_x(true), 'ok|1/T/No/<n a1="v">x</n>|mut=1/T/No/<n a1="v">x</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_1()
    begin
        Check('X.3NMN', Cells.X_3NMN(false), Cells.X_3NMN(true), 'ok|2/EC/No/<n>\r\n  <e1 />\r\n  <!--m2-->\r\n</n>|mut=2/EC/No/<n>\r\n  <e1 m="1" />\r\n  <!--m2-->\r\n</n>');
        Check('X.3NMNt', Cells.X_3NMNt(false), Cells.X_3NMNt(true), 'ok|2/TC/No/<n>t1<!--m2--></n>|T1=t1|mut=2/TC/No/<n>MUT<!--m2--></n>');
        Check('X.3NMA', Cells.X_3NMA(false), Cells.X_3NMA(true), 'ok|2/EC/No/<n>\r\n  <e1 />\r\n  <!--m2-->\r\n</n>|mut=2/EC/No/<n>\r\n  <e1 m="1" />\r\n  <!--m2-->\r\n</n>|Q=<q>\r\n  <!--m2-->\r\n</q>');
        Check('X.3NMAt', Cells.X_3NMAt(false), Cells.X_3NMAt(true), 'ok|2/TC/No/<n>t1<!--m2--></n>|T1=t1|mut=2/TC/No/<n>MUT<!--m2--></n>|Q=<q>\r\n  <!--m2-->\r\n</q>');
        Check('X.3NDN', Cells.X_3NDN(false), Cells.X_3NDN(true), 'ok|2/ED/No/<n>\r\n  <e1 /><![CDATA[d2]]></n>|mut=2/ED/No/<n>\r\n  <e1 m="1" /><![CDATA[d2]]></n>');
        Check('X.3NDNt', Cells.X_3NDNt(false), Cells.X_3NDNt(true), 'ok|2/TD/No/<n>t1<![CDATA[d2]]></n>|T1=t1|mut=2/TD/No/<n>MUT<![CDATA[d2]]></n>');
        Check('X.3NDA', Cells.X_3NDA(false), Cells.X_3NDA(true), 'ok|2/ED/No/<n>\r\n  <e1 /><![CDATA[d2]]></n>|mut=2/ED/No/<n>\r\n  <e1 m="1" /><![CDATA[d2]]></n>|Q=<q><![CDATA[d2]]></q>');
        Check('X.3NDAt', Cells.X_3NDAt(false), Cells.X_3NDAt(true), 'ok|2/TD/No/<n>t1<![CDATA[d2]]></n>|T1=t1|mut=2/TD/No/<n>MUT<![CDATA[d2]]></n>|Q=<q><![CDATA[d2]]></q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_2()
    begin
        Check('X.3NIN', Cells.X_3NIN(false), Cells.X_3NIN(true), 'ok|2/EP/No/<n>\r\n  <e1 />\r\n  <?i2 dd?>\r\n</n>|mut=2/EP/No/<n>\r\n  <e1 m="1" />\r\n  <?i2 dd?>\r\n</n>');
        Check('X.3NINt', Cells.X_3NINt(false), Cells.X_3NINt(true), 'ok|2/TP/No/<n>t1<?i2 dd?></n>|T1=t1|mut=2/TP/No/<n>MUT<?i2 dd?></n>');
        Check('X.3NIA', Cells.X_3NIA(false), Cells.X_3NIA(true), 'ok|2/EP/No/<n>\r\n  <e1 />\r\n  <?i2 dd?>\r\n</n>|mut=2/EP/No/<n>\r\n  <e1 m="1" />\r\n  <?i2 dd?>\r\n</n>|Q=<q>\r\n  <?i2 dd?>\r\n</q>');
        Check('X.3NIAt', Cells.X_3NIAt(false), Cells.X_3NIAt(true), 'ok|2/TP/No/<n>t1<?i2 dd?></n>|T1=t1|mut=2/TP/No/<n>MUT<?i2 dd?></n>|Q=<q>\r\n  <?i2 dd?>\r\n</q>');
        Check('X.3NAN', Cells.X_3NAN(false), Cells.X_3NAN(true), 'ok|1/E/No/<n a2="v">\r\n  <e1 />\r\n</n>|mut=1/E/No/<n a2="v">\r\n  <e1 m="1" />\r\n</n>');
        Check('X.3NANt', Cells.X_3NANt(false), Cells.X_3NANt(true), 'ok|1/T/No/<n a2="v">t1</n>|T1=t1|mut=1/T/No/<n a2="v">MUT</n>');
        Check('X.3NAA', Cells.X_3NAA(false), Cells.X_3NAA(true), 'ok|1/E/No/<n a2="v">\r\n  <e1 />\r\n</n>|mut=1/E/No/<n a2="v">\r\n  <e1 m="1" />\r\n</n>|Q=<q a2="v" />');
        Check('X.3NAAt', Cells.X_3NAAt(false), Cells.X_3NAAt(true), 'ok|1/T/No/<n a2="v">t1</n>|T1=t1|mut=1/T/No/<n a2="v">MUT</n>|Q=<q a2="v" />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_3()
    begin
        Check('X.3NTN', Cells.X_3NTN(false), Cells.X_3NTN(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|mut=2/ET/No/<n>\r\n  <e1 m="1" />t2</n>');
        Check('X.3NTNt', Cells.X_3NTNt(false), Cells.X_3NTNt(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|mut=2/TT/No/<n>MUTt2</n>');
        Check('X.3NTA', Cells.X_3NTA(false), Cells.X_3NTA(true), 'ok|2/ET/No/<n>\r\n  <e1 />t2</n>|mut=2/ET/No/<n>\r\n  <e1 m="1" />t2</n>|Q=<q>t2</q>');
        Check('X.3NTAt', Cells.X_3NTAt(false), Cells.X_3NTAt(true), 'ok|2/TT/No/<n>t1t2</n>|T1=t1|mut=2/TT/No/<n>MUTt2</n>|Q=<q>t2</q>');
        Check('X.3NEN', Cells.X_3NEN(false), Cells.X_3NEN(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 />\r\n</n>');
        Check('X.3NENt', Cells.X_3NENt(false), Cells.X_3NENt(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 /></n>');
        Check('X.3NEA', Cells.X_3NEA(false), Cells.X_3NEA(true), 'ok|2/EE/No/<n>\r\n  <e1 />\r\n  <e2 />\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1" />\r\n  <e2 />\r\n</n>|Q=<q>\r\n  <e2 />\r\n</q>');
        Check('X.3NEAt', Cells.X_3NEAt(false), Cells.X_3NEAt(true), 'ok|2/TE/No/<n>t1<e2 /></n>|T1=t1|mut=2/TE/No/<n>MUT<e2 /></n>|Q=<q>\r\n  <e2 />\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_4()
    begin
        Check('X.EKN', Cells.X_EKN(false), Cells.X_EKN(true), 'ok|1/E/No/<n>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=1/E/No/<n>\r\n  <e1 m="1">c<ce /></e1>\r\n</n>');
        Check('X.EKA', Cells.X_EKA(false), Cells.X_EKA(true), 'ok|1/E/No/<n>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=1/E/No/<n>\r\n  <e1>c<ce /></e1>\r\n</n>|Q=<q>\r\n  <e1 m="1">c<ce /></e1>\r\n</q>');
        Check('X.EKR', Cells.X_EKR(false), Cells.X_EKR(true), 'ok|1/E/No/<n>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=1/E/No/<n>\r\n  <e1 m="1">c<ce /></e1>\r\n</n>|Q=<q />');
        Check('X.EKD', Cells.X_EKD(false), Cells.X_EKD(true), 'ok|1/E/No/<n>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=1/E/No/<n>\r\n  <e1>c<ce /></e1>\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1">c<ce /></e1>');
        Check('X.T0', Cells.X_T0(false), Cells.X_T0(true), 'ok|1/T/No/<n></n>|T1=|mut=1/T/No/<n>MUT</n>');
        Check('X.T0e', Cells.X_T0e(false), Cells.X_T0e(true), 'ok|1/T/No/<n></n>|T1=|mut=1/T/No/<n>MUT</n>');
        Check('X.T0x', Cells.X_T0x(false), Cells.X_T0x(true), 'ok|1/T/No/<n>x</n>|T1=x|mut=1/T/No/<n>MUT</n>');
        Check('X.ET0', Cells.X_ET0(false), Cells.X_ET0(true), 'ok|2/ET/No/<n>\r\n  <e1 /></n>|T1=|mut=2/ET/No/<n>\r\n  <e1 m="1" />MUT</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_5()
    begin
        Check('X.T0T', Cells.X_T0T(false), Cells.X_T0T(true), 'ok|2/TT/No/<n>t2</n>|T1=|T2=t2|mut=2/TT/No/<n>MUTMUT</n>');
        Check('X.ET0x', Cells.X_ET0x(false), Cells.X_ET0x(true), 'ok|2/ET/No/<n>\r\n  <e1 />x</n>|T1=x|mut=2/ET/No/<n>\r\n  <e1 m="1" />MUT</n>');
        Check('X.Ens', Cells.X_Ens(false), Cells.X_Ens(true), 'ok|1/E/No/<n>\r\n  <e1 xmlns="urn:x" />\r\n</n>|mut=1/E/No/<n>\r\n  <e1 m="1" xmlns="urn:x" />\r\n</n>');
        Check('X.Ens2', Cells.X_Ens2(false), Cells.X_Ens2(true), 'ok|2/ET/No/<n>\r\n  <e1 xmlns="urn:x" />t2</n>|T2=t2|mut=2/ET/No/<n>\r\n  <e1 m="1" xmlns="urn:x" />MUT</n>');
        Check('X.Eat', Cells.X_Eat(false), Cells.X_Eat(true), 'ok|2/ET/No/<n>\r\n  <e1 z="1" />x</n>|mut=2/ET/No/<n>\r\n  <e1 z="1" m="1" />x</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_EKN()
    begin
        Check('X.EKN.same', Cells.X_EKN_same(false), Cells.X_EKN_same(true), 'ok|2/EE/No/<n>\r\n  <e1>c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1">c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_EKA()
    begin
        Check('X.EKA.same', Cells.X_EKA_same(false), Cells.X_EKA_same(true), 'ok|2/EE/No/<n>\r\n  <e1>c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=2/EE/No/<n>\r\n  <e1>c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>|Q=<q>\r\n  <e1 m="1">c<ce /></e1>\r\n</q>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_EKR()
    begin
        Check('X.EKR.same', Cells.X_EKR_same(false), Cells.X_EKR_same(true), 'ok|2/EE/No/<n>\r\n  <e1>c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=2/EE/No/<n>\r\n  <e1 m="1">c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>|Q=<q />');
        Observer.Verify();
    end;

    [Test]
    procedure Create_X_EKD()
    begin
        Check('X.EKD.same', Cells.X_EKD_same(false), Cells.X_EKD_same(true), 'ok|2/EE/No/<n>\r\n  <e1>c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>|mut=2/EE/No/<n>\r\n  <e1>c<ce /></e1>\r\n  <e1>c<ce /></e1>\r\n</n>|Doc=<?xml version="1.0" encoding="utf-16"?>\r\n<e1 m="1">c<ce /></e1>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Y_1()
    begin
        Check('Y.Lce', Cells.Y_Lce(false), Cells.Y_Lce(false), 'ok|1/T/No/<n>&lt;ce /&gt;</n>|LW=[<ce />]|mut=1/T/No/<n>&lt;ce /&gt;</n>');
        Check('Y.Llive', Cells.Y_Llive(false), Cells.Y_Llive(false), 'ok|1/T/No/<n>c</n>|LW=[c]|mut=1/T/No/<n>c</n>');
        Check('Y.Lrem', Cells.Y_Lrem(false), Cells.Y_Lrem(false), 'ok|1/T/No/<n>c</n>|LW=[c]|mut=1/T/No/<n>c</n>');
        Check('Y.LdescE', Cells.Y_LdescE(false), Cells.Y_LdescE(false), 'ok|1/T/No/<n>&lt;ce /&gt;</n>|LW=[<ce />]|mut=1/T/No/<n>&lt;ce /&gt;</n>');
        Check('Y.LNsX', Cells.Y_LNsX(false), Cells.Y_LNsX(false), 'ok|2/ET/No/<n>\r\n  <e1 />urn:x&lt;ce /&gt;</n>|LW=[<ce />]|mut=2/ET/No/<n>\r\n  <e1 m="1" />urn:x&lt;ce /&gt;</n>');
        Check('Y.LescT', Cells.Y_LescT(false), Cells.Y_LescT(false), 'ok|1/T/No/<n>a&amp;lt;b&amp;amp;c&amp;gt;d</n>|LW=[a&lt;b&amp;c&gt;d]|mut=1/T/No/<n>a&amp;lt;b&amp;amp;c&amp;gt;d</n>');
        Check('Y.LescE', Cells.Y_LescE(false), Cells.Y_LescE(false), 'ok|1/T/No/<n>&lt;ce z="x&amp;quot;y&amp;amp;&amp;lt;&amp;gt;''q"&gt;a&amp;lt;b&amp;amp;&lt;/ce&gt;</n>|LW=[<ce z="x&quot;y&amp;&lt;&gt;''q">a&lt;b&amp;</ce>]|mut=1/T/No/<n>&lt;ce z="x&amp;quot;y&amp;amp;&amp;lt;&amp;gt;''q"&gt;a&amp;lt;b&amp;amp;&lt;/ce&gt;</n>');
        Check('Y.LescD', Cells.Y_LescD(false), Cells.Y_LescD(false), 'ok|1/T/No/<n>&lt;![CDATA[a&lt;b&amp;]]]]&gt;</n>|LW=[<![CDATA[a<b&]]]]>]|mut=1/T/No/<n>&lt;![CDATA[a&lt;b&amp;]]]]&gt;</n>');
        Observer.Verify();
    end;

    [Test]
    procedure Create_Y_2()
    begin
        Check('Y.LescC', Cells.Y_LescC(false), Cells.Y_LescC(false), 'ok|1/T/No/<n>&lt;!--a&lt;b&amp;--&gt;</n>|LW=[<!--a<b&-->]|mut=1/T/No/<n>&lt;!--a&lt;b&amp;--&gt;</n>');
        Check('Y.LescA', Cells.Y_LescA(false), Cells.Y_LescA(false), 'ok|1/T/No/<n>k="a&amp;quot;b&amp;amp;&amp;lt;&amp;gt;"</n>|LW=[k="a&quot;b&amp;&lt;&gt;"]|mut=1/T/No/<n>k="a&amp;quot;b&amp;amp;&amp;lt;&amp;gt;"</n>');
        Check('Y.LescNs', Cells.Y_LescNs(false), Cells.Y_LescNs(false), 'ok|1/T/No/<n>&lt;ce xmlns="urn:x" /&gt;</n>|LW=[<ce xmlns="urn:x" />]|mut=1/T/No/<n>&lt;ce xmlns="urn:x" /&gt;</n>');
        Check('Y.LescPre', Cells.Y_LescPre(false), Cells.Y_LescPre(false), 'ok|1/T/No/<n>&lt;ce xmlns="urn:x"&gt;\r\n  &lt;cf xmlns="urn:y" /&gt;\r\n&lt;/ce&gt;</n>|LW=[<ce xmlns="urn:x">\r\n  <cf xmlns="urn:y" />\r\n</ce>]|mut=1/T/No/<n>&lt;ce xmlns="urn:x"&gt;\r\n  &lt;cf xmlns="urn:y" /&gt;\r\n&lt;/ce&gt;</n>');
        Check('Y.LescNL', Cells.Y_LescNL(false), Cells.Y_LescNL(false), 'ok|1/T/No/<n>a&lt;e /&gt;</n>|LW=[a][][<e />]|mut=1/T/No/<n>a&lt;e /&gt;</n>');
        Check('Y.LescEmptyT', Cells.Y_LescEmptyT(false), Cells.Y_LescEmptyT(false), 'ok|0//No/<n></n>|LW=[]|mut=0//No/<n></n>');
        Observer.Verify();
    end;

}
