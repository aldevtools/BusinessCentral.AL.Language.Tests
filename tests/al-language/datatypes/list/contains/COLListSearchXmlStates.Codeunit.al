// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-contains-method
// Scope: in-scope
// Fixtures used: codeunit 69160 "Probe Observer", codeunit 60019 ALTFixtureCleanup
// Probe: written for aldevtools/BusinessCentral.AL.Runner#8173, next to codeunit 76810 "COL List Search Xml"; measured with a small standalone
//   app on BC 28.5, then by the CI run of this pull request.
//
// The area: List.Contains, IndexOf, LastIndexOf and Remove (result used and as a statement) on a List of each of the 14 XML types that hold,
// view or manage nodes (all but XmlReadOptions and XmlWriteOptions), in the states that codeunit 76810 does not measure: detached and attached
// nodes, every way to read a node again, every kind of node in an XmlNode, variables that were never assigned, cleared or left empty by a
// search without a hit, array elements, documents filled without Create, nodes after an edit, and lists that were never filled or were
// emptied.
// Each search is one fact "Contains|IndexOf|LastIndexOf|Remove|Count after Remove". An error is recorded with its code and text, and
// as "same error" when the member before it raised the same one. Find searches the list Other, V, V; FindOnly the list V.
//
// Result: the same node is found, whatever its content, place or way of reading it. Another node is not found, also with the same content.
//   - A node added to a second parent is copied there: the list holds the first one. An XmlDeclaration set into a second document is not copied:
//     it is found through both documents. An attribute keeps its node when its value is written.
//   - An unassigned or cleared variable is found through itself and through a copy of it. A never-assigned element of an array is also found
//     through another element of the same array, and so is a document that was filled through one of them.
//   - Two other unassigned or cleared variables: an XmlDocument is not found, an XmlNode raises InvalidComparison, the other types NotInitialized.
//   - One side holds a node and the other does not: an XmlNode or XmlDocument is not found, the other types raise NotInitialized.
//   - Remove as a statement removes the first hit and does nothing without one. An empty list finds nothing and raises nothing.
//   - XmlNodeList, XmlAttributeCollection, XmlNameTable, XmlNamespaceManager: a variable (assigned, never assigned or cleared) is found through
//     itself and a copy. Any other one raises InvalidComparison, assigned or not, except an XmlAttributeCollection read again from the same element,
//     which is found.
// BC versions: 27.5, 28.5, 29.0

codeunit 76837 "COL List Search Xml States"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
    end;

    [TryFunction]
    local procedure TryNode(var L: List of [XmlNode]; var V: XmlNode; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchNode(var L: List of [XmlNode]; var V: XmlNode) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryNode(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindNode(var Other: XmlNode; var V: XmlNode; var S: XmlNode): Text
    var
        L: List of [XmlNode];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchNode(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyNode(var V: XmlNode; var S: XmlNode): Text
    var
        L: List of [XmlNode];
    begin
        L.Add(V);
        exit(SearchNode(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementNode(var V: XmlNode; var S: XmlNode): Text
    var
        L: List of [XmlNode];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryNode(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryElement(var L: List of [XmlElement]; var V: XmlElement; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchElement(var L: List of [XmlElement]; var V: XmlElement) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryElement(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindElement(var Other: XmlElement; var V: XmlElement; var S: XmlElement): Text
    var
        L: List of [XmlElement];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchElement(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyElement(var V: XmlElement; var S: XmlElement): Text
    var
        L: List of [XmlElement];
    begin
        L.Add(V);
        exit(SearchElement(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementElement(var V: XmlElement; var S: XmlElement): Text
    var
        L: List of [XmlElement];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryElement(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryDocument(var L: List of [XmlDocument]; var V: XmlDocument; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchDocument(var L: List of [XmlDocument]; var V: XmlDocument) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryDocument(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindDocument(var Other: XmlDocument; var V: XmlDocument; var S: XmlDocument): Text
    var
        L: List of [XmlDocument];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchDocument(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyDocument(var V: XmlDocument; var S: XmlDocument): Text
    var
        L: List of [XmlDocument];
    begin
        L.Add(V);
        exit(SearchDocument(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementDocument(var V: XmlDocument; var S: XmlDocument): Text
    var
        L: List of [XmlDocument];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryDocument(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryAttribute(var L: List of [XmlAttribute]; var V: XmlAttribute; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchAttribute(var L: List of [XmlAttribute]; var V: XmlAttribute) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryAttribute(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindAttribute(var Other: XmlAttribute; var V: XmlAttribute; var S: XmlAttribute): Text
    var
        L: List of [XmlAttribute];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchAttribute(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyAttribute(var V: XmlAttribute; var S: XmlAttribute): Text
    var
        L: List of [XmlAttribute];
    begin
        L.Add(V);
        exit(SearchAttribute(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementAttribute(var V: XmlAttribute; var S: XmlAttribute): Text
    var
        L: List of [XmlAttribute];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryAttribute(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryText(var L: List of [XmlText]; var V: XmlText; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchText(var L: List of [XmlText]; var V: XmlText) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryText(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindText(var Other: XmlText; var V: XmlText; var S: XmlText): Text
    var
        L: List of [XmlText];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchText(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyText(var V: XmlText; var S: XmlText): Text
    var
        L: List of [XmlText];
    begin
        L.Add(V);
        exit(SearchText(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementText(var V: XmlText; var S: XmlText): Text
    var
        L: List of [XmlText];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryText(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryCData(var L: List of [XmlCData]; var V: XmlCData; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchCData(var L: List of [XmlCData]; var V: XmlCData) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryCData(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindCData(var Other: XmlCData; var V: XmlCData; var S: XmlCData): Text
    var
        L: List of [XmlCData];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchCData(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyCData(var V: XmlCData; var S: XmlCData): Text
    var
        L: List of [XmlCData];
    begin
        L.Add(V);
        exit(SearchCData(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementCData(var V: XmlCData; var S: XmlCData): Text
    var
        L: List of [XmlCData];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryCData(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryComment(var L: List of [XmlComment]; var V: XmlComment; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchComment(var L: List of [XmlComment]; var V: XmlComment) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryComment(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindComment(var Other: XmlComment; var V: XmlComment; var S: XmlComment): Text
    var
        L: List of [XmlComment];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchComment(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyComment(var V: XmlComment; var S: XmlComment): Text
    var
        L: List of [XmlComment];
    begin
        L.Add(V);
        exit(SearchComment(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementComment(var V: XmlComment; var S: XmlComment): Text
    var
        L: List of [XmlComment];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryComment(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryProcessingInstruction(var L: List of [XmlProcessingInstruction]; var V: XmlProcessingInstruction; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchProcessingInstruction(var L: List of [XmlProcessingInstruction]; var V: XmlProcessingInstruction) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryProcessingInstruction(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindProcessingInstruction(var Other: XmlProcessingInstruction; var V: XmlProcessingInstruction; var S: XmlProcessingInstruction): Text
    var
        L: List of [XmlProcessingInstruction];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchProcessingInstruction(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyProcessingInstruction(var V: XmlProcessingInstruction; var S: XmlProcessingInstruction): Text
    var
        L: List of [XmlProcessingInstruction];
    begin
        L.Add(V);
        exit(SearchProcessingInstruction(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementProcessingInstruction(var V: XmlProcessingInstruction; var S: XmlProcessingInstruction): Text
    var
        L: List of [XmlProcessingInstruction];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryProcessingInstruction(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryDeclaration(var L: List of [XmlDeclaration]; var V: XmlDeclaration; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchDeclaration(var L: List of [XmlDeclaration]; var V: XmlDeclaration) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryDeclaration(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindDeclaration(var Other: XmlDeclaration; var V: XmlDeclaration; var S: XmlDeclaration): Text
    var
        L: List of [XmlDeclaration];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchDeclaration(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyDeclaration(var V: XmlDeclaration; var S: XmlDeclaration): Text
    var
        L: List of [XmlDeclaration];
    begin
        L.Add(V);
        exit(SearchDeclaration(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementDeclaration(var V: XmlDeclaration; var S: XmlDeclaration): Text
    var
        L: List of [XmlDeclaration];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryDeclaration(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryDocumentType(var L: List of [XmlDocumentType]; var V: XmlDocumentType; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchDocumentType(var L: List of [XmlDocumentType]; var V: XmlDocumentType) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryDocumentType(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindDocumentType(var Other: XmlDocumentType; var V: XmlDocumentType; var S: XmlDocumentType): Text
    var
        L: List of [XmlDocumentType];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchDocumentType(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyDocumentType(var V: XmlDocumentType; var S: XmlDocumentType): Text
    var
        L: List of [XmlDocumentType];
    begin
        L.Add(V);
        exit(SearchDocumentType(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementDocumentType(var V: XmlDocumentType; var S: XmlDocumentType): Text
    var
        L: List of [XmlDocumentType];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryDocumentType(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryNodeList(var L: List of [XmlNodeList]; var V: XmlNodeList; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchNodeList(var L: List of [XmlNodeList]; var V: XmlNodeList) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryNodeList(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindNodeList(var Other: XmlNodeList; var V: XmlNodeList; var S: XmlNodeList): Text
    var
        L: List of [XmlNodeList];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchNodeList(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyNodeList(var V: XmlNodeList; var S: XmlNodeList): Text
    var
        L: List of [XmlNodeList];
    begin
        L.Add(V);
        exit(SearchNodeList(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementNodeList(var V: XmlNodeList; var S: XmlNodeList): Text
    var
        L: List of [XmlNodeList];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryNodeList(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryAttributeCollection(var L: List of [XmlAttributeCollection]; var V: XmlAttributeCollection; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchAttributeCollection(var L: List of [XmlAttributeCollection]; var V: XmlAttributeCollection) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryAttributeCollection(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindAttributeCollection(var Other: XmlAttributeCollection; var V: XmlAttributeCollection; var S: XmlAttributeCollection): Text
    var
        L: List of [XmlAttributeCollection];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchAttributeCollection(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyAttributeCollection(var V: XmlAttributeCollection; var S: XmlAttributeCollection): Text
    var
        L: List of [XmlAttributeCollection];
    begin
        L.Add(V);
        exit(SearchAttributeCollection(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementAttributeCollection(var V: XmlAttributeCollection; var S: XmlAttributeCollection): Text
    var
        L: List of [XmlAttributeCollection];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryAttributeCollection(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryNamespaceManager(var L: List of [XmlNamespaceManager]; var V: XmlNamespaceManager; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchNamespaceManager(var L: List of [XmlNamespaceManager]; var V: XmlNamespaceManager) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryNamespaceManager(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindNamespaceManager(var Other: XmlNamespaceManager; var V: XmlNamespaceManager; var S: XmlNamespaceManager): Text
    var
        L: List of [XmlNamespaceManager];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchNamespaceManager(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyNamespaceManager(var V: XmlNamespaceManager; var S: XmlNamespaceManager): Text
    var
        L: List of [XmlNamespaceManager];
    begin
        L.Add(V);
        exit(SearchNamespaceManager(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementNamespaceManager(var V: XmlNamespaceManager; var S: XmlNamespaceManager): Text
    var
        L: List of [XmlNamespaceManager];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryNamespaceManager(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    [TryFunction]
    local procedure TryNameTable(var L: List of [XmlNameTable]; var V: XmlNameTable; Member: Integer; var R: Text)
    begin
        case Member of
            1:
                R := Format(L.Contains(V));
            2:
                R := Format(L.IndexOf(V));
            3:
                R := Format(L.LastIndexOf(V));
            4:
                R := Format(L.Remove(V));
            5:
                L.Remove(V);
        end;
    end;

    local procedure SearchNameTable(var L: List of [XmlNameTable]; var V: XmlNameTable) Result: Text
    var
        Member: Integer;
        LastError: Text;
        R: Text;
    begin
        for Member := 1 to 4 do
            if TryNameTable(L, V, Member, R) then
                Result += R + '|'
            else
                Result += Failed(LastError);
        Result += Format(L.Count());
    end;

    /// Searches S in the list Other, V, V.
    local procedure FindNameTable(var Other: XmlNameTable; var V: XmlNameTable; var S: XmlNameTable): Text
    var
        L: List of [XmlNameTable];
    begin
        L.Add(Other);
        L.Add(V);
        L.Add(V);
        exit(SearchNameTable(L, S));
    end;

    /// Searches S in the list that holds only V.
    local procedure FindOnlyNameTable(var V: XmlNameTable; var S: XmlNameTable): Text
    var
        L: List of [XmlNameTable];
    begin
        L.Add(V);
        exit(SearchNameTable(L, S));
    end;

    /// Runs `L.Remove(S);` as a statement on the list V, V.
    local procedure RemoveStatementNameTable(var V: XmlNameTable; var S: XmlNameTable): Text
    var
        L: List of [XmlNameTable];
        LastError: Text;
        R: Text;
    begin
        L.Add(V);
        L.Add(V);
        if not TryNameTable(L, S, 5, R) then
            exit(Failed(LastError) + Format(L.Count()));
        exit(Format(L.Count()));
    end;

    /// Code and text of the error; 'same error' when the member before raised the same one.
    local procedure Failed(var LastError: Text): Text
    var
        Error: Text;
    begin
        Error := 'ERR ' + GetLastErrorCode() + ': ' + GetLastErrorText();
        if Error = LastError then
            exit('same error|');
        LastError := Error;
        exit(Error + '|');
    end;

    [Test]
    procedure XmlNodeList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlNode;
        S: XmlNode;
        B: array[2] of XmlNode;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyNode(U, U));
        Observer.Observe('copy', FindOnlyNode(U, S));
        Observer.Observe('array element', FindOnlyNode(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlNode;
        U2: XmlNode;
        B: array[2] of XmlNode;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyNode(U, U2));
        Observer.Observe('other element of the same array', FindOnlyNode(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementNode(U, U2));
        Observer.Expect('other variable', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlNode;
        V: XmlNode;
    begin
        Initialize();

        V := XmlElement.Create('a', '', 'x').AsXmlNode();
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyNode(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyNode(U, V));
        Observer.Observe('assigned behind an unassigned one', FindNode(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindNode(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'No|0|0|No|1');
        Observer.Expect('assigned in a list of an unassigned one', 'No|0|0|No|1');
        Observer.Expect('assigned behind an unassigned one', 'Yes|2|3|Yes|2');
        Observer.Expect('unassigned behind an assigned one', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlNode;
        S: XmlNode;
    begin
        Initialize();

        C := XmlElement.Create('a', '', 'x').AsXmlNode();
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyNode(C, C));
        Observer.Observe('copy', FindOnlyNode(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlNode;
        C2: XmlNode;
        U: XmlNode;
    begin
        Initialize();

        C := XmlElement.Create('a', '', 'x').AsXmlNode();
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyNode(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyNode(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyNode(C, U));
        Observer.Expect('other cleared variable', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlNode;
        V: XmlNode;
    begin
        Initialize();

        C := XmlElement.Create('a', '', 'x').AsXmlNode();
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyNode(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyNode(C, V));
        Observer.Expect('cleared in a list of its old value', 'No|0|0|No|1');
        Observer.Expect('old value in a list of a cleared one', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlNode;
        S: XmlNode;
        U: XmlNode;
    begin
        Initialize();

        V := XmlElement.Create('a', '', 'x').AsXmlNode();
        S := XmlElement.Create('a', '', 'x').AsXmlNode();
        Observer.Observe('hit', RemoveStatementNode(V, V));
        Observer.Observe('miss', RemoveStatementNode(V, S));
        Observer.Observe('unassigned hit', RemoveStatementNode(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlNode];
        L2: List of [XmlNode];
        L3: List of [XmlNode];
        V: XmlNode;
        U: XmlNode;
    begin
        Initialize();

        V := XmlElement.Create('a', '', 'x').AsXmlNode();
        Observer.Observe('never filled', SearchNode(L, V));
        Observer.Observe('never filled, unassigned', SearchNode(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchNode(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchNode(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlElement;
        S: XmlElement;
        B: array[2] of XmlElement;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyElement(U, U));
        Observer.Observe('copy', FindOnlyElement(U, S));
        Observer.Observe('array element', FindOnlyElement(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlElement;
        U2: XmlElement;
        B: array[2] of XmlElement;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyElement(U, U2));
        Observer.Observe('other element of the same array', FindOnlyElement(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementElement(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlElement;
        V: XmlElement;
    begin
        Initialize();

        V := XmlElement.Create('a', '', 'x');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyElement(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyElement(U, V));
        Observer.Observe('assigned behind an unassigned one', FindElement(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindElement(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlElement;
        S: XmlElement;
    begin
        Initialize();

        C := XmlElement.Create('a', '', 'x');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyElement(C, C));
        Observer.Observe('copy', FindOnlyElement(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlElement;
        C2: XmlElement;
        U: XmlElement;
    begin
        Initialize();

        C := XmlElement.Create('a', '', 'x');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyElement(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyElement(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyElement(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlElement;
        V: XmlElement;
    begin
        Initialize();

        C := XmlElement.Create('a', '', 'x');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyElement(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyElement(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlElement;
        S: XmlElement;
        U: XmlElement;
    begin
        Initialize();

        V := XmlElement.Create('a', '', 'x');
        S := XmlElement.Create('a', '', 'x');
        Observer.Observe('hit', RemoveStatementElement(V, V));
        Observer.Observe('miss', RemoveStatementElement(V, S));
        Observer.Observe('unassigned hit', RemoveStatementElement(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlElement];
        L2: List of [XmlElement];
        L3: List of [XmlElement];
        V: XmlElement;
        U: XmlElement;
    begin
        Initialize();

        V := XmlElement.Create('a', '', 'x');
        Observer.Observe('never filled', SearchElement(L, V));
        Observer.Observe('never filled, unassigned', SearchElement(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchElement(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchElement(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDocument;
        S: XmlDocument;
        B: array[2] of XmlDocument;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyDocument(U, U));
        Observer.Observe('copy', FindOnlyDocument(U, S));
        Observer.Observe('array element', FindOnlyDocument(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDocument;
        U2: XmlDocument;
        B: array[2] of XmlDocument;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyDocument(U, U2));
        Observer.Observe('other element of the same array', FindOnlyDocument(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementDocument(U, U2));
        Observer.Expect('other variable', 'No|0|0|No|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', '2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDocument;
        V: XmlDocument;
    begin
        Initialize();

        V := XmlDocument.Create();
        V.Add(XmlElement.Create('a', '', 'x'));
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyDocument(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyDocument(U, V));
        Observer.Observe('assigned behind an unassigned one', FindDocument(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindDocument(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'No|0|0|No|1');
        Observer.Expect('assigned in a list of an unassigned one', 'No|0|0|No|1');
        Observer.Expect('assigned behind an unassigned one', 'Yes|2|3|Yes|2');
        Observer.Expect('unassigned behind an assigned one', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDocument;
        S: XmlDocument;
    begin
        Initialize();

        C := XmlDocument.Create();
        C.Add(XmlElement.Create('a', '', 'x'));
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyDocument(C, C));
        Observer.Observe('copy', FindOnlyDocument(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDocument;
        C2: XmlDocument;
        U: XmlDocument;
    begin
        Initialize();

        C := XmlDocument.Create();
        C.Add(XmlElement.Create('a', '', 'x'));
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyDocument(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyDocument(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyDocument(C, U));
        Observer.Expect('other cleared variable', 'No|0|0|No|1');
        Observer.Expect('cleared in a list of an unassigned one', 'No|0|0|No|1');
        Observer.Expect('unassigned in a list of a cleared one', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDocument;
        V: XmlDocument;
    begin
        Initialize();

        C := XmlDocument.Create();
        C.Add(XmlElement.Create('a', '', 'x'));
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyDocument(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyDocument(C, V));
        Observer.Expect('cleared in a list of its old value', 'No|0|0|No|1');
        Observer.Expect('old value in a list of a cleared one', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocument;
        S: XmlDocument;
        U: XmlDocument;
    begin
        Initialize();

        V := XmlDocument.Create();
        V.Add(XmlElement.Create('a', '', 'x'));
        S := XmlDocument.Create();
        S.Add(XmlElement.Create('a', '', 'x'));
        Observer.Observe('hit', RemoveStatementDocument(V, V));
        Observer.Observe('miss', RemoveStatementDocument(V, S));
        Observer.Observe('unassigned hit', RemoveStatementDocument(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlDocument];
        L2: List of [XmlDocument];
        L3: List of [XmlDocument];
        V: XmlDocument;
        U: XmlDocument;
    begin
        Initialize();

        V := XmlDocument.Create();
        V.Add(XmlElement.Create('a', '', 'x'));
        Observer.Observe('never filled', SearchDocument(L, V));
        Observer.Observe('never filled, unassigned', SearchDocument(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchDocument(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchDocument(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlAttribute;
        S: XmlAttribute;
        B: array[2] of XmlAttribute;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyAttribute(U, U));
        Observer.Observe('copy', FindOnlyAttribute(U, S));
        Observer.Observe('array element', FindOnlyAttribute(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlAttribute;
        U2: XmlAttribute;
        B: array[2] of XmlAttribute;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyAttribute(U, U2));
        Observer.Observe('other element of the same array', FindOnlyAttribute(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementAttribute(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlAttribute;
        V: XmlAttribute;
    begin
        Initialize();

        V := XmlAttribute.Create('a', '1');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyAttribute(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyAttribute(U, V));
        Observer.Observe('assigned behind an unassigned one', FindAttribute(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindAttribute(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlAttribute;
        S: XmlAttribute;
    begin
        Initialize();

        C := XmlAttribute.Create('a', '1');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyAttribute(C, C));
        Observer.Observe('copy', FindOnlyAttribute(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlAttribute;
        C2: XmlAttribute;
        U: XmlAttribute;
    begin
        Initialize();

        C := XmlAttribute.Create('a', '1');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyAttribute(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyAttribute(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyAttribute(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlAttribute;
        V: XmlAttribute;
    begin
        Initialize();

        C := XmlAttribute.Create('a', '1');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyAttribute(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyAttribute(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlAttribute;
        S: XmlAttribute;
        U: XmlAttribute;
    begin
        Initialize();

        V := XmlAttribute.Create('a', '1');
        S := XmlAttribute.Create('a', '1');
        Observer.Observe('hit', RemoveStatementAttribute(V, V));
        Observer.Observe('miss', RemoveStatementAttribute(V, S));
        Observer.Observe('unassigned hit', RemoveStatementAttribute(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlAttribute];
        L2: List of [XmlAttribute];
        L3: List of [XmlAttribute];
        V: XmlAttribute;
        U: XmlAttribute;
    begin
        Initialize();

        V := XmlAttribute.Create('a', '1');
        Observer.Observe('never filled', SearchAttribute(L, V));
        Observer.Observe('never filled, unassigned', SearchAttribute(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchAttribute(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchAttribute(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlText;
        S: XmlText;
        B: array[2] of XmlText;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyText(U, U));
        Observer.Observe('copy', FindOnlyText(U, S));
        Observer.Observe('array element', FindOnlyText(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlText;
        U2: XmlText;
        B: array[2] of XmlText;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyText(U, U2));
        Observer.Observe('other element of the same array', FindOnlyText(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementText(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlText;
        V: XmlText;
    begin
        Initialize();

        V := XmlText.Create('a');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyText(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyText(U, V));
        Observer.Observe('assigned behind an unassigned one', FindText(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindText(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlText;
        S: XmlText;
    begin
        Initialize();

        C := XmlText.Create('a');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyText(C, C));
        Observer.Observe('copy', FindOnlyText(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlText;
        C2: XmlText;
        U: XmlText;
    begin
        Initialize();

        C := XmlText.Create('a');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyText(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyText(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyText(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlText;
        V: XmlText;
    begin
        Initialize();

        C := XmlText.Create('a');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyText(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyText(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlText variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlText;
        S: XmlText;
        U: XmlText;
    begin
        Initialize();

        V := XmlText.Create('a');
        S := XmlText.Create('a');
        Observer.Observe('hit', RemoveStatementText(V, V));
        Observer.Observe('miss', RemoveStatementText(V, S));
        Observer.Observe('unassigned hit', RemoveStatementText(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlText];
        L2: List of [XmlText];
        L3: List of [XmlText];
        V: XmlText;
        U: XmlText;
    begin
        Initialize();

        V := XmlText.Create('a');
        Observer.Observe('never filled', SearchText(L, V));
        Observer.Observe('never filled, unassigned', SearchText(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchText(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchText(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlCData;
        S: XmlCData;
        B: array[2] of XmlCData;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyCData(U, U));
        Observer.Observe('copy', FindOnlyCData(U, S));
        Observer.Observe('array element', FindOnlyCData(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlCData;
        U2: XmlCData;
        B: array[2] of XmlCData;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyCData(U, U2));
        Observer.Observe('other element of the same array', FindOnlyCData(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementCData(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlCData;
        V: XmlCData;
    begin
        Initialize();

        V := XmlCData.Create('a');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyCData(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyCData(U, V));
        Observer.Observe('assigned behind an unassigned one', FindCData(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindCData(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlCData;
        S: XmlCData;
    begin
        Initialize();

        C := XmlCData.Create('a');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyCData(C, C));
        Observer.Observe('copy', FindOnlyCData(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlCData;
        C2: XmlCData;
        U: XmlCData;
    begin
        Initialize();

        C := XmlCData.Create('a');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyCData(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyCData(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyCData(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlCData;
        V: XmlCData;
    begin
        Initialize();

        C := XmlCData.Create('a');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyCData(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyCData(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlCData variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlCData;
        S: XmlCData;
        U: XmlCData;
    begin
        Initialize();

        V := XmlCData.Create('a');
        S := XmlCData.Create('a');
        Observer.Observe('hit', RemoveStatementCData(V, V));
        Observer.Observe('miss', RemoveStatementCData(V, S));
        Observer.Observe('unassigned hit', RemoveStatementCData(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlCData];
        L2: List of [XmlCData];
        L3: List of [XmlCData];
        V: XmlCData;
        U: XmlCData;
    begin
        Initialize();

        V := XmlCData.Create('a');
        Observer.Observe('never filled', SearchCData(L, V));
        Observer.Observe('never filled, unassigned', SearchCData(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchCData(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchCData(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlComment;
        S: XmlComment;
        B: array[2] of XmlComment;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyComment(U, U));
        Observer.Observe('copy', FindOnlyComment(U, S));
        Observer.Observe('array element', FindOnlyComment(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlComment;
        U2: XmlComment;
        B: array[2] of XmlComment;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyComment(U, U2));
        Observer.Observe('other element of the same array', FindOnlyComment(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementComment(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlComment;
        V: XmlComment;
    begin
        Initialize();

        V := XmlComment.Create('a');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyComment(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyComment(U, V));
        Observer.Observe('assigned behind an unassigned one', FindComment(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindComment(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlComment;
        S: XmlComment;
    begin
        Initialize();

        C := XmlComment.Create('a');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyComment(C, C));
        Observer.Observe('copy', FindOnlyComment(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlComment;
        C2: XmlComment;
        U: XmlComment;
    begin
        Initialize();

        C := XmlComment.Create('a');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyComment(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyComment(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyComment(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlComment;
        V: XmlComment;
    begin
        Initialize();

        C := XmlComment.Create('a');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyComment(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyComment(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlComment variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlComment;
        S: XmlComment;
        U: XmlComment;
    begin
        Initialize();

        V := XmlComment.Create('a');
        S := XmlComment.Create('a');
        Observer.Observe('hit', RemoveStatementComment(V, V));
        Observer.Observe('miss', RemoveStatementComment(V, S));
        Observer.Observe('unassigned hit', RemoveStatementComment(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlComment];
        L2: List of [XmlComment];
        L3: List of [XmlComment];
        V: XmlComment;
        U: XmlComment;
    begin
        Initialize();

        V := XmlComment.Create('a');
        Observer.Observe('never filled', SearchComment(L, V));
        Observer.Observe('never filled, unassigned', SearchComment(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchComment(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchComment(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlProcessingInstruction;
        S: XmlProcessingInstruction;
        B: array[2] of XmlProcessingInstruction;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyProcessingInstruction(U, U));
        Observer.Observe('copy', FindOnlyProcessingInstruction(U, S));
        Observer.Observe('array element', FindOnlyProcessingInstruction(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlProcessingInstruction;
        U2: XmlProcessingInstruction;
        B: array[2] of XmlProcessingInstruction;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyProcessingInstruction(U, U2));
        Observer.Observe('other element of the same array', FindOnlyProcessingInstruction(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementProcessingInstruction(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlProcessingInstruction;
        V: XmlProcessingInstruction;
    begin
        Initialize();

        V := XmlProcessingInstruction.Create('a', 'x');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyProcessingInstruction(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyProcessingInstruction(U, V));
        Observer.Observe('assigned behind an unassigned one', FindProcessingInstruction(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindProcessingInstruction(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlProcessingInstruction;
        S: XmlProcessingInstruction;
    begin
        Initialize();

        C := XmlProcessingInstruction.Create('a', 'x');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyProcessingInstruction(C, C));
        Observer.Observe('copy', FindOnlyProcessingInstruction(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlProcessingInstruction;
        C2: XmlProcessingInstruction;
        U: XmlProcessingInstruction;
    begin
        Initialize();

        C := XmlProcessingInstruction.Create('a', 'x');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyProcessingInstruction(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyProcessingInstruction(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyProcessingInstruction(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlProcessingInstruction;
        V: XmlProcessingInstruction;
    begin
        Initialize();

        C := XmlProcessingInstruction.Create('a', 'x');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyProcessingInstruction(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyProcessingInstruction(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlProcessingInstruction variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlProcessingInstruction;
        S: XmlProcessingInstruction;
        U: XmlProcessingInstruction;
    begin
        Initialize();

        V := XmlProcessingInstruction.Create('a', 'x');
        S := XmlProcessingInstruction.Create('a', 'x');
        Observer.Observe('hit', RemoveStatementProcessingInstruction(V, V));
        Observer.Observe('miss', RemoveStatementProcessingInstruction(V, S));
        Observer.Observe('unassigned hit', RemoveStatementProcessingInstruction(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlProcessingInstruction];
        L2: List of [XmlProcessingInstruction];
        L3: List of [XmlProcessingInstruction];
        V: XmlProcessingInstruction;
        U: XmlProcessingInstruction;
    begin
        Initialize();

        V := XmlProcessingInstruction.Create('a', 'x');
        Observer.Observe('never filled', SearchProcessingInstruction(L, V));
        Observer.Observe('never filled, unassigned', SearchProcessingInstruction(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchProcessingInstruction(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchProcessingInstruction(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDeclaration;
        S: XmlDeclaration;
        B: array[2] of XmlDeclaration;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyDeclaration(U, U));
        Observer.Observe('copy', FindOnlyDeclaration(U, S));
        Observer.Observe('array element', FindOnlyDeclaration(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDeclaration;
        U2: XmlDeclaration;
        B: array[2] of XmlDeclaration;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyDeclaration(U, U2));
        Observer.Observe('other element of the same array', FindOnlyDeclaration(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementDeclaration(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDeclaration;
        V: XmlDeclaration;
    begin
        Initialize();

        V := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyDeclaration(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyDeclaration(U, V));
        Observer.Observe('assigned behind an unassigned one', FindDeclaration(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindDeclaration(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDeclaration;
        S: XmlDeclaration;
    begin
        Initialize();

        C := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyDeclaration(C, C));
        Observer.Observe('copy', FindOnlyDeclaration(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDeclaration;
        C2: XmlDeclaration;
        U: XmlDeclaration;
    begin
        Initialize();

        C := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyDeclaration(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyDeclaration(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyDeclaration(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDeclaration;
        V: XmlDeclaration;
    begin
        Initialize();

        C := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyDeclaration(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyDeclaration(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDeclaration variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDeclaration;
        S: XmlDeclaration;
        U: XmlDeclaration;
    begin
        Initialize();

        V := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        S := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        Observer.Observe('hit', RemoveStatementDeclaration(V, V));
        Observer.Observe('miss', RemoveStatementDeclaration(V, S));
        Observer.Observe('unassigned hit', RemoveStatementDeclaration(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlDeclaration];
        L2: List of [XmlDeclaration];
        L3: List of [XmlDeclaration];
        V: XmlDeclaration;
        U: XmlDeclaration;
    begin
        Initialize();

        V := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        Observer.Observe('never filled', SearchDeclaration(L, V));
        Observer.Observe('never filled, unassigned', SearchDeclaration(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchDeclaration(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchDeclaration(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_Unassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDocumentType;
        S: XmlDocumentType;
        B: array[2] of XmlDocumentType;
    begin
        Initialize();

        S := U;
        Observer.Observe('same', FindOnlyDocumentType(U, U));
        Observer.Observe('copy', FindOnlyDocumentType(U, S));
        Observer.Observe('array element', FindOnlyDocumentType(B[1], B[1]));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('array element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_OtherUnassigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDocumentType;
        U2: XmlDocumentType;
        B: array[2] of XmlDocumentType;
    begin
        Initialize();

        Observer.Observe('other variable', FindOnlyDocumentType(U, U2));
        Observer.Observe('other element of the same array', FindOnlyDocumentType(B[1], B[2]));
        Observer.Observe('remove statement', RemoveStatementDocumentType(U, U2));
        Observer.Expect('other variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Expect('other element of the same array', 'Yes|1|1|Yes|0');
        Observer.Expect('remove statement', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        U: XmlDocumentType;
        V: XmlDocumentType;
    begin
        Initialize();

        V := XmlDocumentType.Create('a', '', '', '');
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyDocumentType(V, U));
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyDocumentType(U, V));
        Observer.Observe('assigned behind an unassigned one', FindDocumentType(U, V, V));
        Observer.Observe('unassigned behind an assigned one', FindDocumentType(V, U, U));
        Observer.Expect('unassigned in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Expect('assigned behind an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|3|same error|3');
        Observer.Expect('unassigned behind an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDocumentType;
        S: XmlDocumentType;
    begin
        Initialize();

        C := XmlDocumentType.Create('a', '', '', '');
        Clear(C);
        S := C;
        Observer.Observe('same', FindOnlyDocumentType(C, C));
        Observer.Observe('copy', FindOnlyDocumentType(C, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_OtherCleared()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDocumentType;
        C2: XmlDocumentType;
        U: XmlDocumentType;
    begin
        Initialize();

        C := XmlDocumentType.Create('a', '', '', '');
        C2 := C;
        Clear(C);
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyDocumentType(C, C2));
        Observer.Observe('cleared in a list of an unassigned one', FindOnlyDocumentType(U, C));
        Observer.Observe('unassigned in a list of a cleared one', FindOnlyDocumentType(C, U));
        Observer.Expect('other cleared variable', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Expect('cleared in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_ClearedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        C: XmlDocumentType;
        V: XmlDocumentType;
    begin
        Initialize();

        C := XmlDocumentType.Create('a', '', '', '');
        V := C;
        Clear(C);
        Observer.Observe('cleared in a list of its old value', FindOnlyDocumentType(V, C));
        Observer.Observe('old value in a list of a cleared one', FindOnlyDocumentType(C, V));
        Observer.Expect('cleared in a list of its old value', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Expect('old value in a list of a cleared one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlDocumentType variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocumentType;
        S: XmlDocumentType;
        U: XmlDocumentType;
    begin
        Initialize();

        V := XmlDocumentType.Create('a', '', '', '');
        S := XmlDocumentType.Create('a', '', '', '');
        Observer.Observe('hit', RemoveStatementDocumentType(V, V));
        Observer.Observe('miss', RemoveStatementDocumentType(V, S));
        Observer.Observe('unassigned hit', RemoveStatementDocumentType(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('miss', '2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_EmptyList()
    var
        Observer: Codeunit "Probe Observer";
        L: List of [XmlDocumentType];
        L2: List of [XmlDocumentType];
        L3: List of [XmlDocumentType];
        V: XmlDocumentType;
        U: XmlDocumentType;
    begin
        Initialize();

        V := XmlDocumentType.Create('a', '', '', '');
        Observer.Observe('never filled', SearchDocumentType(L, V));
        Observer.Observe('never filled, unassigned', SearchDocumentType(L, U));
        L2.Add(V);
        L2.Remove(V);
        Observer.Observe('emptied by Remove', SearchDocumentType(L2, V));
        L3.Add(V);
        Clear(L3);
        Observer.Observe('emptied by Clear', SearchDocumentType(L3, V));
        if not L.Contains(V) then
            L.Add(V);
        if not L.Contains(V) then
            L.Add(V);
        Observer.Observe('add if missing', Format(L.Count()));
        Observer.Expect('never filled', 'No|0|0|No|0');
        Observer.Expect('never filled, unassigned', 'No|0|0|No|0');
        Observer.Expect('emptied by Remove', 'No|0|0|No|0');
        Observer.Expect('emptied by Clear', 'No|0|0|No|0');
        Observer.Expect('add if missing', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_Detached()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlElement;
        S: XmlElement;
        O: XmlElement;
    begin
        Initialize();

        V := XmlElement.Create('a', '', 'x');
        O := XmlElement.Create('b', '', 'x');
        S := V;
        Observer.Observe('same', FindElement(O, V, V));
        Observer.Observe('copy', FindElement(O, V, S));
        S := V.AsXmlNode().AsXmlElement();
        Observer.Observe('through a node', FindElement(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_BelowRoot()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        Root: XmlElement;
        Child: XmlElement;
        S: XmlElement;
        N: XmlNode;
        NL: XmlNodeList;
        T: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        Root := XmlElement.Create('root');
        D.Add(Root);
        Child := XmlElement.Create('a', '', 'x');
        Root.Add(Child);
        Root.Add(XmlElement.Create('a', '', 'x'));
        Observer.Observe('same', FindElement(Root, Child, Child));
        Found := D.SelectSingleNode('/root/a[1]', N);
        S := N.AsXmlElement();
        Observer.Observe('select single node', Format(Found) + ' ' + FindElement(Root, Child, S));
        NL := Root.GetChildElements();
        Found := NL.Get(1, N);
        S := N.AsXmlElement();
        Observer.Observe('child elements', Format(Found) + ' ' + FindElement(Root, Child, S));
        Found := NL.Get(2, N);
        S := N.AsXmlElement();
        Observer.Observe('sibling with the same content', Format(Found) + ' ' + FindElement(Root, Child, S));
        Found := Child.GetParent(S);
        Observer.Observe('parent', Format(Found) + ' ' + FindElement(Child, Root, S));
        Found := Child.GetChildNodes().Get(1, T);
        Found := T.GetParent(S);
        Observer.Observe('parent of the text', Format(Found) + ' ' + FindElement(Root, Child, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('select single node', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('child elements', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('sibling with the same content', 'Yes No|0|0|No|3');
        Observer.Expect('parent', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('parent of the text', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_AttachedElement()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        Root: XmlElement;
        Child: XmlElement;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
        NL: XmlNodeList;
        L: List of [XmlNode];
        Found: Boolean;
        I: Integer;
    begin
        Initialize();

        D := XmlDocument.Create();
        Root := XmlElement.Create('root');
        D.Add(Root);
        Child := XmlElement.Create('a', '', 'x');
        Root.Add(Child);
        Root.Add(XmlElement.Create('a', '', 'x'));
        V := Child.AsXmlNode();
        O := Root.AsXmlNode();
        Observer.Observe('same', FindNode(O, V, V));
        S := Child.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        Found := D.SelectSingleNode('/root/a[1]', S);
        Observer.Observe('select single node', Format(Found) + ' ' + FindNode(O, V, S));
        Found := D.SelectNodes('/root/a', NL);
        Found := NL.Get(1, S);
        Observer.Observe('node list get', Format(Found) + ' ' + FindNode(O, V, S));
        foreach S in NL do
            L.Add(S);
        foreach S in Root.GetChildNodes() do begin
            I += 1;
            Observer.Observe('position in a second loop ' + Format(I), Format(L.IndexOf(S)));
        end;
        Observer.Observe('call as argument', Format(L.IndexOf(Child.AsXmlNode())));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('select single node', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('node list get', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('position in a second loop 1', '1');
        Observer.Expect('position in a second loop 2', '2');
        Observer.Expect('call as argument', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfDocument()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        D := XmlDocument.Create();
        D.Add(XmlElement.Create('a', '', 'x'));
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := D.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := D.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        D := XmlDocument.Create();
        D.Add(XmlElement.Create('a', '', 'x'));
        S := D.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfAttribute()
    var
        Observer: Codeunit "Probe Observer";
        A: XmlAttribute;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        A := XmlAttribute.Create('a', '1');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := A.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := A.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        A := XmlAttribute.Create('a', '1');
        S := A.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfText()
    var
        Observer: Codeunit "Probe Observer";
        T: XmlText;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        T := XmlText.Create('a');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := T.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := T.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        T := XmlText.Create('a');
        S := T.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfCdata()
    var
        Observer: Codeunit "Probe Observer";
        CD: XmlCData;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        CD := XmlCData.Create('a');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := CD.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := CD.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        CD := XmlCData.Create('a');
        S := CD.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfComment()
    var
        Observer: Codeunit "Probe Observer";
        Co: XmlComment;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        Co := XmlComment.Create('a');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := Co.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := Co.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        Co := XmlComment.Create('a');
        S := Co.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfProcessingInstruction()
    var
        Observer: Codeunit "Probe Observer";
        P: XmlProcessingInstruction;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        P := XmlProcessingInstruction.Create('a', 'x');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := P.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := P.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        P := XmlProcessingInstruction.Create('a', 'x');
        S := P.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfDeclaration()
    var
        Observer: Codeunit "Probe Observer";
        De: XmlDeclaration;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        De := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := De.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := De.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        De := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        S := De.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfDocumentType()
    var
        Observer: Codeunit "Probe Observer";
        Ty: XmlDocumentType;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
    begin
        Initialize();

        Ty := XmlDocumentType.Create('a', '', '', '');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        V := Ty.AsXmlNode();
        S := V;
        Observer.Observe('same', FindNode(O, V, V));
        Observer.Observe('copy', FindNode(O, V, S));
        S := Ty.AsXmlNode();
        Observer.Observe('as node again', FindNode(O, V, S));
        Ty := XmlDocumentType.Create('a', '', '', '');
        S := Ty.AsXmlNode();
        Observer.Observe('same content, other node', FindNode(O, V, S));
        Observer.Observe('behind it', FindNode(V, O, O));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('as node again', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Expect('behind it', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_AttachedText()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlNode;
        S: XmlNode;
        O: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        Found := E.GetChildNodes().Get(1, V);
        Found := E.GetChildNodes().Get(1, S);
        Observer.Observe('read again', Format(Found) + ' ' + FindNode(O, V, S));
        Observer.Expect('read again', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_NodeOfUnassignedElement()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlNode;
        S: XmlNode;
    begin
        Initialize();

        V := E.AsXmlNode();
        S := V;
        Observer.Observe('same', FindOnlyNode(V, V));
        Observer.Observe('copy', FindOnlyNode(V, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_OtherNodeOfUnassignedElement()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlNode;
        S: XmlNode;
        U: XmlNode;
    begin
        Initialize();

        V := E.AsXmlNode();
        S := E.AsXmlNode();
        Observer.Observe('as node again', FindOnlyNode(V, S));
        S := E2.AsXmlNode();
        Observer.Observe('of another unassigned element', FindOnlyNode(V, S));
        Observer.Observe('unassigned node', FindOnlyNode(V, U));
        Observer.Expect('as node again', 'Yes|1|1|Yes|0');
        Observer.Expect('of another unassigned element', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Expect('unassigned node', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_AfterMissedSelect()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        V: XmlNode;
        O: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        D.Add(XmlElement.Create('a', '', 'x'));
        O := XmlElement.Create('b', '', 'x').AsXmlNode();
        Found := D.SelectSingleNode('/b', V);
        Observer.Observe('same', Format(Found) + ' ' + FindOnlyNode(V, V));
        Observer.Observe('assigned in its list', FindOnlyNode(V, O));
        Observer.Observe('in a list of an assigned one', FindOnlyNode(O, V));
        Observer.Expect('same', 'No Yes|1|1|Yes|0');
        Observer.Expect('assigned in its list', 'No|0|0|No|1');
        Observer.Expect('in a list of an assigned one', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_OtherAfterMissedSelect()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        V: XmlNode;
        V2: XmlNode;
        U: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        D.Add(XmlElement.Create('a', '', 'x'));
        Found := D.SelectSingleNode('/b', V);
        Found := D.SelectSingleNode('/b', V2);
        Observer.Observe('unassigned', FindOnlyNode(V, U));
        Observer.Observe('in a list of an unassigned one', FindOnlyNode(U, V));
        Observer.Observe('two of them', FindOnlyNode(V, V2));
        Observer.Expect('unassigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|same error|same error|same error|1');
        Observer.Expect('in a list of an unassigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|same error|same error|same error|1');
        Observer.Expect('two of them', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNode with NavXmlNode.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlText;
        S: XmlText;
        O: XmlText;
    begin
        Initialize();

        V := XmlText.Create('a');
        O := XmlText.Create('b');
        S := V;
        Observer.Observe('same', FindText(O, V, V));
        Observer.Observe('copy', FindText(O, V, S));
        S := V.AsXmlNode().AsXmlText();
        Observer.Observe('through a node', FindText(O, V, S));
        S := XmlText.Create('a');
        Observer.Observe('same content, other node', FindText(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlCData;
        S: XmlCData;
        O: XmlCData;
    begin
        Initialize();

        V := XmlCData.Create('a');
        O := XmlCData.Create('b');
        S := V;
        Observer.Observe('same', FindCData(O, V, V));
        Observer.Observe('copy', FindCData(O, V, S));
        S := V.AsXmlNode().AsXmlCData();
        Observer.Observe('through a node', FindCData(O, V, S));
        S := XmlCData.Create('a');
        Observer.Observe('same content, other node', FindCData(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlComment;
        S: XmlComment;
        O: XmlComment;
    begin
        Initialize();

        V := XmlComment.Create('a');
        O := XmlComment.Create('b');
        S := V;
        Observer.Observe('same', FindComment(O, V, V));
        Observer.Observe('copy', FindComment(O, V, S));
        S := V.AsXmlNode().AsXmlComment();
        Observer.Observe('through a node', FindComment(O, V, S));
        S := XmlComment.Create('a');
        Observer.Observe('same content, other node', FindComment(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlProcessingInstruction;
        S: XmlProcessingInstruction;
        O: XmlProcessingInstruction;
    begin
        Initialize();

        V := XmlProcessingInstruction.Create('a', 'x');
        O := XmlProcessingInstruction.Create('b', 'x');
        S := V;
        Observer.Observe('same', FindProcessingInstruction(O, V, V));
        Observer.Observe('copy', FindProcessingInstruction(O, V, S));
        S := V.AsXmlNode().AsXmlProcessingInstruction();
        Observer.Observe('through a node', FindProcessingInstruction(O, V, S));
        S := XmlProcessingInstruction.Create('a', 'x');
        Observer.Observe('same content, other node', FindProcessingInstruction(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDeclaration;
        S: XmlDeclaration;
        O: XmlDeclaration;
    begin
        Initialize();

        V := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        O := XmlDeclaration.Create('1.0', 'utf-8', 'no');
        S := V;
        Observer.Observe('same', FindDeclaration(O, V, V));
        Observer.Observe('copy', FindDeclaration(O, V, S));
        S := V.AsXmlNode().AsXmlDeclaration();
        Observer.Observe('through a node', FindDeclaration(O, V, S));
        S := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        Observer.Observe('same content, other node', FindDeclaration(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocumentType;
        S: XmlDocumentType;
        O: XmlDocumentType;
    begin
        Initialize();

        V := XmlDocumentType.Create('a', '', '', '');
        O := XmlDocumentType.Create('b', '', '', '');
        S := V;
        Observer.Observe('same', FindDocumentType(O, V, V));
        Observer.Observe('copy', FindDocumentType(O, V, S));
        S := V.AsXmlNode().AsXmlDocumentType();
        Observer.Observe('through a node', FindDocumentType(O, V, S));
        S := XmlDocumentType.Create('a', '', '', '');
        Observer.Observe('same content, other node', FindDocumentType(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Expect('same content, other node', 'No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeListList_Search()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlNodeList;
        S: XmlNodeList;
        U: XmlNodeList;
        U2: XmlNodeList;
        L: List of [XmlNodeList];
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        E.SetAttribute('k', '1');
        V := E.GetChildNodes();
        S := V;
        Observer.Observe('same', FindOnlyNodeList(V, V));
        Observer.Observe('copy', FindOnlyNodeList(V, S));
        S := E.GetChildNodes();
        Observer.Observe('read again', FindOnlyNodeList(V, S));
        Observer.Observe('unassigned', FindOnlyNodeList(U, U));
        Observer.Observe('other unassigned', FindOnlyNodeList(U, U2));
        Observer.Observe('empty list', SearchNodeList(L, V));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('read again', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Expect('unassigned', 'Yes|1|1|Yes|0');
        Observer.Expect('other unassigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Expect('empty list', 'No|0|0|No|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeListList_Search_OtherAssigned()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlNodeList;
        W: XmlNodeList;
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        V := E.GetChildNodes();
        E2 := XmlElement.Create('a', '', 'x');
        W := E2.GetChildNodes();
        Observer.Observe('other assigned', FindOnlyNodeList(V, W));
        Observer.Observe('behind the other', FindNodeList(W, V, V));
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Expect('behind the other', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeListList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlNodeList;
        W: XmlNodeList;
        U: XmlNodeList;
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        V := E.GetChildNodes();
        E2 := XmlElement.Create('a', '', 'x');
        W := E2.GetChildNodes();
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyNodeList(U, V));
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyNodeList(V, U));
        Observer.Expect('assigned in a list of an unassigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of an assigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeListList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlNodeList;
        W: XmlNodeList;
        C: XmlNodeList;
        C2: XmlNodeList;
        S: XmlNodeList;
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        V := E.GetChildNodes();
        E2 := XmlElement.Create('a', '', 'x');
        W := E2.GetChildNodes();
        C := V;
        S := V;
        Clear(C);
        Observer.Observe('cleared', FindOnlyNodeList(C, C));
        C2 := C;
        Observer.Observe('copy of the cleared one', FindOnlyNodeList(C, C2));
        Observer.Observe('cleared in a list of its old value', FindOnlyNodeList(S, C));
        Observer.Observe('old value in a list of the cleared one', FindOnlyNodeList(C, S));
        C2 := W;
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyNodeList(C, C2));
        Observer.Expect('cleared', 'Yes|1|1|Yes|0');
        Observer.Expect('copy of the cleared one', 'Yes|1|1|Yes|0');
        Observer.Expect('cleared in a list of its old value', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Expect('old value in a list of the cleared one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Expect('other cleared variable', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeListList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlNodeList;
        W: XmlNodeList;
        U: XmlNodeList;
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        V := E.GetChildNodes();
        E2 := XmlElement.Create('a', '', 'x');
        W := E2.GetChildNodes();
        Observer.Observe('hit', RemoveStatementNodeList(V, V));
        Observer.Observe('other assigned', RemoveStatementNodeList(V, W));
        Observer.Observe('unassigned hit', RemoveStatementNodeList(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNodeList with NavXmlNodeList.|2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollectionList_Search()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttributeCollection;
        S: XmlAttributeCollection;
        U: XmlAttributeCollection;
        U2: XmlAttributeCollection;
        L: List of [XmlAttributeCollection];
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        E.SetAttribute('k', '1');
        V := E.Attributes();
        S := V;
        Observer.Observe('same', FindOnlyAttributeCollection(V, V));
        Observer.Observe('copy', FindOnlyAttributeCollection(V, S));
        S := E.Attributes();
        Observer.Observe('read again', FindOnlyAttributeCollection(V, S));
        Observer.Observe('unassigned', FindOnlyAttributeCollection(U, U));
        Observer.Observe('other unassigned', FindOnlyAttributeCollection(U, U2));
        Observer.Observe('empty list', SearchAttributeCollection(L, V));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('read again', 'Yes|1|1|Yes|0');
        Observer.Expect('unassigned', 'Yes|1|1|Yes|0');
        Observer.Expect('other unassigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|same error|same error|1');
        Observer.Expect('empty list', 'No|0|0|No|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollectionList_Search_OtherAssigned()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlAttributeCollection;
        W: XmlAttributeCollection;
    begin
        Initialize();

        E := XmlElement.Create('a');
        E.SetAttribute('k', '1');
        V := E.Attributes();
        E2 := XmlElement.Create('a');
        E2.SetAttribute('k', '1');
        W := E2.Attributes();
        Observer.Observe('other assigned', FindOnlyAttributeCollection(V, W));
        Observer.Observe('behind the other', FindAttributeCollection(W, V, V));
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|same error|same error|1');
        Observer.Expect('behind the other', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollectionList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlAttributeCollection;
        W: XmlAttributeCollection;
        U: XmlAttributeCollection;
    begin
        Initialize();

        E := XmlElement.Create('a');
        E.SetAttribute('k', '1');
        V := E.Attributes();
        E2 := XmlElement.Create('a');
        E2.SetAttribute('k', '1');
        W := E2.Attributes();
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyAttributeCollection(U, V));
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyAttributeCollection(V, U));
        Observer.Expect('assigned in a list of an unassigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of an assigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollectionList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlAttributeCollection;
        W: XmlAttributeCollection;
        C: XmlAttributeCollection;
        C2: XmlAttributeCollection;
        S: XmlAttributeCollection;
    begin
        Initialize();

        E := XmlElement.Create('a');
        E.SetAttribute('k', '1');
        V := E.Attributes();
        E2 := XmlElement.Create('a');
        E2.SetAttribute('k', '1');
        W := E2.Attributes();
        C := V;
        S := V;
        Clear(C);
        Observer.Observe('cleared', FindOnlyAttributeCollection(C, C));
        C2 := C;
        Observer.Observe('copy of the cleared one', FindOnlyAttributeCollection(C, C2));
        Observer.Observe('cleared in a list of its old value', FindOnlyAttributeCollection(S, C));
        Observer.Observe('old value in a list of the cleared one', FindOnlyAttributeCollection(C, S));
        C2 := W;
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyAttributeCollection(C, C2));
        Observer.Expect('cleared', 'Yes|1|1|Yes|0');
        Observer.Expect('copy of the cleared one', 'Yes|1|1|Yes|0');
        Observer.Expect('cleared in a list of its old value', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|same error|same error|1');
        Observer.Expect('old value in a list of the cleared one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|same error|same error|1');
        Observer.Expect('other cleared variable', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeCollectionList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        E2: XmlElement;
        V: XmlAttributeCollection;
        W: XmlAttributeCollection;
        U: XmlAttributeCollection;
    begin
        Initialize();

        E := XmlElement.Create('a');
        E.SetAttribute('k', '1');
        V := E.Attributes();
        E2 := XmlElement.Create('a');
        E2.SetAttribute('k', '1');
        W := E2.Attributes();
        Observer.Observe('hit', RemoveStatementAttributeCollection(V, V));
        Observer.Observe('other assigned', RemoveStatementAttributeCollection(V, W));
        Observer.Observe('unassigned hit', RemoveStatementAttributeCollection(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlAttributeCollection with NavXmlAttributeCollection.|2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNameTableList_Search()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlNameTable;
        S: XmlNameTable;
        U: XmlNameTable;
        U2: XmlNameTable;
        L: List of [XmlNameTable];
        M: XmlNamespaceManager;
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        E.SetAttribute('k', '1');
        M.AddNamespace('p', 'urn:p');
        V := M.NameTable();
        S := V;
        Observer.Observe('same', FindOnlyNameTable(V, V));
        Observer.Observe('copy', FindOnlyNameTable(V, S));
        S := M.NameTable();
        Observer.Observe('read again', FindOnlyNameTable(V, S));
        Observer.Observe('unassigned', FindOnlyNameTable(U, U));
        Observer.Observe('other unassigned', FindOnlyNameTable(U, U2));
        Observer.Observe('empty list', SearchNameTable(L, V));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('read again', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Expect('unassigned', 'Yes|1|1|Yes|0');
        Observer.Expect('other unassigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Expect('empty list', 'No|0|0|No|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNameTableList_Search_OtherAssigned()
    var
        Observer: Codeunit "Probe Observer";
        M: XmlNamespaceManager;
        M2: XmlNamespaceManager;
        V: XmlNameTable;
        W: XmlNameTable;
    begin
        Initialize();

        M.AddNamespace('p', 'urn:p');
        V := M.NameTable();
        M2.AddNamespace('p', 'urn:p');
        W := M2.NameTable();
        Observer.Observe('other assigned', FindOnlyNameTable(V, W));
        Observer.Observe('behind the other', FindNameTable(W, V, V));
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Expect('behind the other', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNameTableList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        M: XmlNamespaceManager;
        M2: XmlNamespaceManager;
        V: XmlNameTable;
        W: XmlNameTable;
        U: XmlNameTable;
    begin
        Initialize();

        M.AddNamespace('p', 'urn:p');
        V := M.NameTable();
        M2.AddNamespace('p', 'urn:p');
        W := M2.NameTable();
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyNameTable(U, V));
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyNameTable(V, U));
        Observer.Expect('assigned in a list of an unassigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of an assigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNameTableList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        M: XmlNamespaceManager;
        M2: XmlNamespaceManager;
        V: XmlNameTable;
        W: XmlNameTable;
        C: XmlNameTable;
        C2: XmlNameTable;
        S: XmlNameTable;
    begin
        Initialize();

        M.AddNamespace('p', 'urn:p');
        V := M.NameTable();
        M2.AddNamespace('p', 'urn:p');
        W := M2.NameTable();
        C := V;
        S := V;
        Clear(C);
        Observer.Observe('cleared', FindOnlyNameTable(C, C));
        C2 := C;
        Observer.Observe('copy of the cleared one', FindOnlyNameTable(C, C2));
        Observer.Observe('cleared in a list of its old value', FindOnlyNameTable(S, C));
        Observer.Observe('old value in a list of the cleared one', FindOnlyNameTable(C, S));
        C2 := W;
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyNameTable(C, C2));
        Observer.Expect('cleared', 'Yes|1|1|Yes|0');
        Observer.Expect('copy of the cleared one', 'Yes|1|1|Yes|0');
        Observer.Expect('cleared in a list of its old value', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Expect('old value in a list of the cleared one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Expect('other cleared variable', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNameTableList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        M: XmlNamespaceManager;
        M2: XmlNamespaceManager;
        V: XmlNameTable;
        W: XmlNameTable;
        U: XmlNameTable;
    begin
        Initialize();

        M.AddNamespace('p', 'urn:p');
        V := M.NameTable();
        M2.AddNamespace('p', 'urn:p');
        W := M2.NameTable();
        Observer.Observe('hit', RemoveStatementNameTable(V, V));
        Observer.Observe('other assigned', RemoveStatementNameTable(V, W));
        Observer.Observe('unassigned hit', RemoveStatementNameTable(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNameTable with NavXmlNameTable.|2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNamespaceManagerList_Search()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlNamespaceManager;
        S: XmlNamespaceManager;
        U: XmlNamespaceManager;
        U2: XmlNamespaceManager;
        L: List of [XmlNamespaceManager];
    begin
        Initialize();

        E := XmlElement.Create('a', '', 'x');
        E.SetAttribute('k', '1');
        V.AddNamespace('p', 'urn:p');
        S := V;
        Observer.Observe('same', FindOnlyNamespaceManager(V, V));
        Observer.Observe('copy', FindOnlyNamespaceManager(V, S));
        Observer.Observe('unassigned', FindOnlyNamespaceManager(U, U));
        Observer.Observe('other unassigned', FindOnlyNamespaceManager(U, U2));
        Observer.Observe('empty list', SearchNamespaceManager(L, V));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('unassigned', 'Yes|1|1|Yes|0');
        Observer.Expect('other unassigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|same error|same error|1');
        Observer.Expect('empty list', 'No|0|0|No|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNamespaceManagerList_Search_OtherAssigned()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlNamespaceManager;
        W: XmlNamespaceManager;
    begin
        Initialize();

        V.AddNamespace('p', 'urn:p');
        W.AddNamespace('p', 'urn:p');
        Observer.Observe('other assigned', FindOnlyNamespaceManager(V, W));
        Observer.Observe('behind the other', FindNamespaceManager(W, V, V));
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|same error|same error|1');
        Observer.Expect('behind the other', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|3|same error|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNamespaceManagerList_Search_UnassignedAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlNamespaceManager;
        W: XmlNamespaceManager;
        U: XmlNamespaceManager;
    begin
        Initialize();

        V.AddNamespace('p', 'urn:p');
        W.AddNamespace('p', 'urn:p');
        Observer.Observe('assigned in a list of an unassigned one', FindOnlyNamespaceManager(U, V));
        Observer.Observe('unassigned in a list of an assigned one', FindOnlyNamespaceManager(V, U));
        Observer.Expect('assigned in a list of an unassigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|same error|same error|1');
        Observer.Expect('unassigned in a list of an assigned one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNamespaceManagerList_Search_Cleared()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlNamespaceManager;
        W: XmlNamespaceManager;
        C: XmlNamespaceManager;
        C2: XmlNamespaceManager;
        S: XmlNamespaceManager;
    begin
        Initialize();

        V.AddNamespace('p', 'urn:p');
        W.AddNamespace('p', 'urn:p');
        C := V;
        S := V;
        Clear(C);
        Observer.Observe('cleared', FindOnlyNamespaceManager(C, C));
        C2 := C;
        Observer.Observe('copy of the cleared one', FindOnlyNamespaceManager(C, C2));
        Observer.Observe('cleared in a list of its old value', FindOnlyNamespaceManager(S, C));
        Observer.Observe('old value in a list of the cleared one', FindOnlyNamespaceManager(C, S));
        C2 := W;
        Clear(C2);
        Observer.Observe('other cleared variable', FindOnlyNamespaceManager(C, C2));
        Observer.Expect('cleared', 'Yes|1|1|Yes|0');
        Observer.Expect('copy of the cleared one', 'Yes|1|1|Yes|0');
        Observer.Expect('cleared in a list of its old value', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|same error|same error|1');
        Observer.Expect('old value in a list of the cleared one', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|same error|same error|1');
        Observer.Expect('other cleared variable', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNamespaceManagerList_Remove_Statement()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlNamespaceManager;
        W: XmlNamespaceManager;
        U: XmlNamespaceManager;
    begin
        Initialize();

        V.AddNamespace('p', 'urn:p');
        W.AddNamespace('p', 'urn:p');
        Observer.Observe('hit', RemoveStatementNamespaceManager(V, V));
        Observer.Observe('other assigned', RemoveStatementNamespaceManager(V, W));
        Observer.Observe('unassigned hit', RemoveStatementNamespaceManager(U, U));
        Observer.Expect('hit', '1');
        Observer.Expect('other assigned', 'ERR InvalidComparison: Unable to compare operands of type NavXmlNamespaceManager with NavXmlNamespaceManager.|2');
        Observer.Expect('unassigned hit', '1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_WithoutRoot()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocument;
        S: XmlDocument;
        O: XmlDocument;
    begin
        Initialize();

        V := XmlDocument.Create();
        O := XmlDocument.Create();
        S := V;
        Observer.Observe('same', FindDocument(O, V, V));
        Observer.Observe('copy', FindDocument(O, V, S));
        Observer.Observe('other document without root', FindOnlyDocument(V, O));
        V.Add(XmlElement.Create('a'));
        Observer.Observe('copy after a root was added', FindDocument(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('other document without root', 'No|0|0|No|1');
        Observer.Expect('copy after a root was added', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_ReadFrom()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocument;
        S: XmlDocument;
        O: XmlDocument;
        Root: XmlElement;
        Ok: Boolean;
    begin
        Initialize();

        Ok := XmlDocument.ReadFrom('<a>x</a>', V);
        Ok := XmlDocument.ReadFrom('<a>x</a>', O);
        Observer.Observe('same', FindDocument(O, V, V));
        Ok := V.GetRoot(Root);
        Ok := Root.GetDocument(S);
        Observer.Observe('document of the root', FindDocument(O, V, S));
        Observer.Observe('same text read twice', FindOnlyDocument(V, O));
        S := V;
        Ok := XmlDocument.ReadFrom('<a>x</a>', V);
        Observer.Observe('variable read into again', FindOnlyDocument(S, V));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('document of the root', 'Yes|2|3|Yes|2');
        Observer.Expect('same text read twice', 'No|0|0|No|1');
        Observer.Expect('variable read into again', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_FilledWithoutCreate()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocument;
        S: XmlDocument;
        Root: XmlElement;
        Ok: Boolean;
    begin
        Initialize();

        V.Add(XmlElement.Create('a'));
        Observer.Observe('same', FindOnlyDocument(V, V));
        S := V;
        Observer.Observe('copy', FindOnlyDocument(V, S));
        Ok := V.GetRoot(Root);
        Ok := Root.GetDocument(S);
        Observer.Observe('document of the root', Format(Ok) + ' ' + FindOnlyDocument(V, S));
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Expect('copy', 'Yes|1|1|Yes|0');
        Observer.Expect('document of the root', 'Yes Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_FilledWithoutCreateAndOther()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocument;
        O: XmlDocument;
        A: XmlDocument;
        U: XmlDocument;
    begin
        Initialize();

        V.Add(XmlElement.Create('a'));
        O.Add(XmlElement.Create('a'));
        A := XmlDocument.Create();
        Observer.Observe('other filled one', FindOnlyDocument(V, O));
        Observer.Observe('unassigned', FindOnlyDocument(V, U));
        Observer.Observe('in a list of an unassigned one', FindOnlyDocument(U, V));
        Observer.Expect('other filled one', 'No|0|0|No|1');
        Observer.Expect('unassigned', 'No|0|0|No|1');
        Observer.Expect('in a list of an unassigned one', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_FilledWithoutCreateAndAssigned()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocument;
        A: XmlDocument;
    begin
        Initialize();

        V.Add(XmlElement.Create('a'));
        A := XmlDocument.Create();
        Observer.Observe('assigned in its list', FindOnlyDocument(V, A));
        Observer.Observe('in a list of an assigned one', FindOnlyDocument(A, V));
        Observer.Expect('assigned in its list', 'No|0|0|No|1');
        Observer.Expect('in a list of an assigned one', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_FilledAfterAdd()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlDocument;
        L: List of [XmlDocument];
        S: XmlDocument;
        Root: XmlElement;
        Ok: Boolean;
    begin
        Initialize();

        L.Add(V);
        V.Add(XmlElement.Create('a'));
        S := L.Get(1);
        Ok := S.GetRoot(Root);
        Observer.Observe('root in the list', Format(Ok));
        Observer.Observe('same', SearchDocument(L, V));
        Observer.Expect('root in the list', 'Yes');
        Observer.Expect('same', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_AssignedArrayElements()
    var
        Observer: Codeunit "Probe Observer";
        C: array[3] of XmlDocument;
        Ok: Boolean;
    begin
        Initialize();

        C[1] := XmlDocument.Create();
        C[2] := XmlDocument.Create();
        Observer.Observe('same element', FindDocument(C[2], C[1], C[1]));
        Observer.Observe('other element', FindOnlyDocument(C[1], C[2]));
        Ok := XmlDocument.ReadFrom('<a/>', C[2]);
        Observer.Observe('read into an element', FindOnlyDocument(C[1], C[2]));
        Observer.Observe('unassigned element', FindOnlyDocument(C[2], C[3]));
        Observer.Expect('same element', 'Yes|2|3|Yes|2');
        Observer.Expect('other element', 'No|0|0|No|1');
        Observer.Expect('read into an element', 'No|0|0|No|1');
        Observer.Expect('unassigned element', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentList_Search_FilledArrayElement()
    var
        Observer: Codeunit "Probe Observer";
        B: array[2] of XmlDocument;
    begin
        Initialize();

        B[1].Add(XmlElement.Create('a'));
        Observer.Observe('other element', FindOnlyDocument(B[1], B[2]));
        Observer.Expect('other element', 'Yes|1|1|Yes|0');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_AssignedArrayElements()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        B: array[3] of XmlElement;
        Ok: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        D.Add(XmlElement.Create('a', '', 'x'));
        B[1] := XmlElement.Create('a');
        Ok := D.GetRoot(B[2]);
        Observer.Observe('other element', Format(Ok) + ' ' + FindOnlyElement(B[1], B[2]));
        Observer.Observe('unassigned element', FindOnlyElement(B[2], B[3]));
        Observer.Expect('other element', 'Yes No|0|0|No|1');
        Observer.Expect('unassigned element', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlElement variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlNodeList_Search_AssignedArrayElements()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        B: array[3] of XmlNode;
        Ok: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        D.Add(XmlElement.Create('a', '', 'x'));
        B[1] := XmlElement.Create('a').AsXmlNode();
        Ok := D.SelectSingleNode('/a', B[2]);
        Observer.Observe('other element', Format(Ok) + ' ' + FindOnlyNode(B[1], B[2]));
        Observer.Observe('unassigned element', FindOnlyNode(B[2], B[3]));
        Observer.Expect('other element', 'Yes No|0|0|No|1');
        Observer.Expect('unassigned element', 'No|0|0|No|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_ReadBack()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        V: XmlDeclaration;
        S: XmlDeclaration;
        O: XmlDeclaration;
        Found: Boolean;
        S2: XmlDeclaration;
    begin
        Initialize();

        D := XmlDocument.Create();
        V := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        O := XmlDeclaration.Create('1.0', 'utf-8', 'no');
        D.SetDeclaration(V);
        Found := D.GetDeclaration(S);
        Observer.Observe('same after it was put into a document', FindDeclaration(O, V, V));
        Observer.Observe('read back', Format(Found) + ' ' + FindDeclaration(O, V, S));
        Found := D.GetDeclaration(S2);
        Observer.Observe('read twice', Format(Found) + ' ' + FindDeclaration(O, S, S2));
        Observer.Expect('same after it was put into a document', 'Yes|2|3|Yes|2');
        Observer.Expect('read back', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('read twice', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_SecondDocument()
    var
        Observer: Codeunit "Probe Observer";
        D2: XmlDocument;
        D: XmlDocument;
        V: XmlDeclaration;
        S: XmlDeclaration;
        O: XmlDeclaration;
        Found: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        D2 := XmlDocument.Create();
        V := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        O := XmlDeclaration.Create('1.0', 'utf-8', 'no');
        D.SetDeclaration(V);
        D2.SetDeclaration(V);
        Found := D.GetDeclaration(S);
        Observer.Observe('read from the first', Format(Found) + ' ' + FindDeclaration(O, V, S));
        Found := D2.GetDeclaration(S);
        Observer.Observe('read from the second', Format(Found) + ' ' + FindDeclaration(O, V, S));
        Observer.Expect('read from the first', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('read from the second', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_ReadFrom()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        V: XmlDeclaration;
        S: XmlDeclaration;
        O: XmlDeclaration;
        Found: Boolean;
        S2: XmlDeclaration;
    begin
        Initialize();

        O := XmlDeclaration.Create('1.0', 'utf-8', 'no');
        XmlDocument.ReadFrom('<?xml version="1.0" encoding="utf-8" standalone="yes"?><a/>', D);
        Found := D.GetDeclaration(S);
        Found := D.GetDeclaration(S2);
        Observer.Observe('read twice', Format(Found) + ' ' + FindDeclaration(O, S, S2));
        Observer.Expect('read twice', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDeclarationList_Search_Replaced()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        V: XmlDeclaration;
        S: XmlDeclaration;
        O: XmlDeclaration;
        Found: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        V := XmlDeclaration.Create('1.0', 'utf-8', 'yes');
        O := XmlDeclaration.Create('1.0', 'utf-8', 'no');
        D.SetDeclaration(V);
        D.SetDeclaration(O);
        Observer.Observe('the replaced one', FindDeclaration(O, V, V));
        Found := D.GetDeclaration(S);
        Observer.Observe('the new one', Format(Found) + ' ' + FindDeclaration(V, O, S));
        Observer.Expect('the replaced one', 'Yes|2|3|Yes|2');
        Observer.Expect('the new one', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_ReadBack()
    var
        Observer: Codeunit "Probe Observer";
        D: XmlDocument;
        V: XmlDocumentType;
        S: XmlDocumentType;
        O: XmlDocumentType;
        Found: Boolean;
        S2: XmlDocumentType;
    begin
        Initialize();

        D := XmlDocument.Create();
        V := XmlDocumentType.Create('a', '', '', '');
        O := XmlDocumentType.Create('b', '', '', '');
        D.Add(V);
        Found := D.GetDocumentType(S);
        Observer.Observe('same after it was put into a document', FindDocumentType(O, V, V));
        Observer.Observe('read back', Format(Found) + ' ' + FindDocumentType(O, V, S));
        Found := D.GetDocumentType(S2);
        Observer.Observe('read twice', Format(Found) + ' ' + FindDocumentType(O, S, S2));
        Observer.Expect('same after it was put into a document', 'Yes|2|3|Yes|2');
        Observer.Expect('read back', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('read twice', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlDocumentTypeList_Search_SecondDocument()
    var
        Observer: Codeunit "Probe Observer";
        D2: XmlDocument;
        D: XmlDocument;
        V: XmlDocumentType;
        S: XmlDocumentType;
        O: XmlDocumentType;
        Found: Boolean;
    begin
        Initialize();

        D := XmlDocument.Create();
        D2 := XmlDocument.Create();
        V := XmlDocumentType.Create('a', '', '', '');
        O := XmlDocumentType.Create('b', '', '', '');
        D.Add(V);
        D2.Add(V);
        Found := D.GetDocumentType(S);
        Observer.Observe('read from the first', Format(Found) + ' ' + FindDocumentType(O, V, S));
        Found := D2.GetDocumentType(S);
        Observer.Observe('read from the second', Format(Found) + ' ' + FindDocumentType(O, V, S));
        Observer.Expect('read from the first', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('read from the second', 'Yes No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlTextList_Search_InElements()
    var
        Observer: Codeunit "Probe Observer";
        P: XmlElement;
        Q: XmlElement;
        N: XmlNode;
        V: XmlText;
        S: XmlText;
        O: XmlText;
        Found: Boolean;
    begin
        Initialize();

        P := XmlElement.Create('p');
        Q := XmlElement.Create('q');
        V := XmlText.Create('a');
        O := XmlText.Create('b');
        P.Add(V);
        Found := P.GetChildNodes().Get(1, N);
        S := N.AsXmlText();
        Observer.Observe('read back', Format(Found) + ' ' + FindText(O, V, S));
        Q.Add(V);
        Found := Q.GetChildNodes().Get(1, N);
        S := N.AsXmlText();
        Observer.Observe('added to a second element', Format(Found) + ' ' + FindText(O, V, S));
        Observer.Expect('read back', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('added to a second element', 'Yes No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCDataList_Search_InElements()
    var
        Observer: Codeunit "Probe Observer";
        P: XmlElement;
        Q: XmlElement;
        N: XmlNode;
        V: XmlCData;
        S: XmlCData;
        O: XmlCData;
        Found: Boolean;
    begin
        Initialize();

        P := XmlElement.Create('p');
        Q := XmlElement.Create('q');
        V := XmlCData.Create('a');
        O := XmlCData.Create('b');
        P.Add(V);
        Found := P.GetChildNodes().Get(1, N);
        S := N.AsXmlCData();
        Observer.Observe('read back', Format(Found) + ' ' + FindCData(O, V, S));
        Q.Add(V);
        Found := Q.GetChildNodes().Get(1, N);
        S := N.AsXmlCData();
        Observer.Observe('added to a second element', Format(Found) + ' ' + FindCData(O, V, S));
        Observer.Expect('read back', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('added to a second element', 'Yes No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlCommentList_Search_InElements()
    var
        Observer: Codeunit "Probe Observer";
        P: XmlElement;
        Q: XmlElement;
        N: XmlNode;
        V: XmlComment;
        S: XmlComment;
        O: XmlComment;
        Found: Boolean;
    begin
        Initialize();

        P := XmlElement.Create('p');
        Q := XmlElement.Create('q');
        V := XmlComment.Create('a');
        O := XmlComment.Create('b');
        P.Add(V);
        Found := P.GetChildNodes().Get(1, N);
        S := N.AsXmlComment();
        Observer.Observe('read back', Format(Found) + ' ' + FindComment(O, V, S));
        Q.Add(V);
        Found := Q.GetChildNodes().Get(1, N);
        S := N.AsXmlComment();
        Observer.Observe('added to a second element', Format(Found) + ' ' + FindComment(O, V, S));
        Observer.Expect('read back', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('added to a second element', 'Yes No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlProcessingInstructionList_Search_InElements()
    var
        Observer: Codeunit "Probe Observer";
        P: XmlElement;
        Q: XmlElement;
        N: XmlNode;
        V: XmlProcessingInstruction;
        S: XmlProcessingInstruction;
        O: XmlProcessingInstruction;
        Found: Boolean;
    begin
        Initialize();

        P := XmlElement.Create('p');
        Q := XmlElement.Create('q');
        V := XmlProcessingInstruction.Create('a', 'x');
        O := XmlProcessingInstruction.Create('b', 'x');
        P.Add(V);
        Found := P.GetChildNodes().Get(1, N);
        S := N.AsXmlProcessingInstruction();
        Observer.Observe('read back', Format(Found) + ' ' + FindProcessingInstruction(O, V, S));
        Q.Add(V);
        Found := Q.GetChildNodes().Get(1, N);
        S := N.AsXmlProcessingInstruction();
        Observer.Observe('added to a second element', Format(Found) + ' ' + FindProcessingInstruction(O, V, S));
        Observer.Expect('read back', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('added to a second element', 'Yes No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_SecondElement()
    var
        Observer: Codeunit "Probe Observer";
        P: XmlElement;
        Q: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        P := XmlElement.Create('p');
        Q := XmlElement.Create('q');
        V := XmlAttribute.Create('a', '1');
        O := XmlAttribute.Create('b', '1');
        P.Add(V);
        Q.Add(V);
        Found := P.Attributes().Get('a', S);
        Observer.Observe('read from the first', Format(Found) + ' ' + FindAttribute(O, V, S));
        Found := Q.Attributes().Get('a', S);
        Observer.Observe('read from the second', Format(Found) + ' ' + FindAttribute(O, V, S));
        Observer.Expect('read from the first', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('read from the second', 'Yes No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_Detached()
    var
        Observer: Codeunit "Probe Observer";
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
    begin
        Initialize();

        V := XmlAttribute.Create('a', '1');
        O := XmlAttribute.Create('b', '1');
        S := V;
        Observer.Observe('same', FindAttribute(O, V, V));
        Observer.Observe('copy', FindAttribute(O, V, S));
        S := V.AsXmlNode().AsXmlAttribute();
        Observer.Observe('through a node', FindAttribute(O, V, S));
        Observer.Expect('same', 'Yes|2|3|Yes|2');
        Observer.Expect('copy', 'Yes|2|3|Yes|2');
        Observer.Expect('through a node', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_Routes()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        N: XmlNode;
        Found: Boolean;
        I: Integer;
    begin
        Initialize();

        E := XmlElement.Create('e');
        V := XmlAttribute.Create('a', '1');
        O := XmlAttribute.Create('b', '1');
        E.Add(V);
        Observer.Observe('added to an element', FindAttribute(O, V, V));
        Found := E.Attributes().Get('a', S);
        Observer.Observe('get by name', Format(Found) + ' ' + FindAttribute(O, V, S));
        Found := E.Attributes().Get(1, S);
        Observer.Observe('get by index', Format(Found) + ' ' + FindAttribute(O, V, S));
        Found := E.SelectSingleNode('@a', N);
        S := N.AsXmlAttribute();
        Observer.Observe('select single node', Format(Found) + ' ' + FindAttribute(O, V, S));
        foreach S in E.Attributes() do
            Observer.Observe('foreach', FindAttribute(O, V, S));
        Observer.Expect('added to an element', 'Yes|2|3|Yes|2');
        Observer.Expect('get by name', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('get by index', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('select single node', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('foreach', 'Yes|2|3|Yes|2');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_AfterWrite()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        S: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        E.SetAttribute('a', '1');
        Found := E.Attributes().Get('a', V);
        O := XmlAttribute.Create('b', '1');
        E.SetAttribute('a', '2');
        Found := E.Attributes().Get('a', S);
        Observer.Observe('after SetAttribute', S.Value() + ' ' + FindAttribute(O, V, S));
        V.Value := '3';
        Observer.Observe('after a write to Value', FindAttribute(O, V, S));
        E.Attributes().Set('a', '4');
        Found := E.Attributes().Get('a', S);
        Observer.Observe('after Attributes().Set', S.Value() + ' ' + FindAttribute(O, V, S));
        E.RemoveAttribute('a');
        E.SetAttribute('a', '3');
        Found := E.Attributes().Get('a', S);
        Observer.Observe('after remove and set', Format(Found) + ' ' + FindAttribute(O, V, S));
        Observer.Expect('after SetAttribute', '2 Yes|2|3|Yes|2');
        Observer.Expect('after a write to Value', 'Yes|2|3|Yes|2');
        Observer.Expect('after Attributes().Set', '4 Yes|2|3|Yes|2');
        Observer.Expect('after remove and set', 'Yes No|0|0|No|3');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_AfterMissedGet()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        O: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        O := XmlAttribute.Create('b', '1');
        E := XmlElement.Create('e');
        Found := E.Attributes().Get('a', V);
        Observer.Observe('same', Format(Found) + ' ' + FindOnlyAttribute(V, V));
        Observer.Observe('assigned in its list', FindOnlyAttribute(V, O));
        Observer.Observe('in a list of an assigned one', FindOnlyAttribute(O, V));
        Observer.Expect('same', 'No Yes|1|1|Yes|0');
        Observer.Expect('assigned in its list', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('in a list of an assigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlAttributeList_Search_OtherAfterMissedGet()
    var
        Observer: Codeunit "Probe Observer";
        E: XmlElement;
        V: XmlAttribute;
        V2: XmlAttribute;
        U: XmlAttribute;
        Found: Boolean;
    begin
        Initialize();

        E := XmlElement.Create('e');
        Found := E.Attributes().Get('a', V);
        Found := E.Attributes().Get('a', V2);
        Observer.Observe('unassigned', FindOnlyAttribute(V, U));
        Observer.Observe('in a list of an unassigned one', FindOnlyAttribute(U, V));
        Observer.Observe('two of them', FindOnlyAttribute(V, V2));
        Observer.Expect('unassigned', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('in a list of an unassigned one', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Expect('two of them', 'ERR NotInitialized: Microsoft.Dynamics.Nav.Runtime.NavXmlAttribute variable not initialized.|same error|same error|same error|1');
        Observer.Verify();
    end;

    [Test]
    procedure XmlElementList_Search_AfterEdit()
    var
        Observer: Codeunit "Probe Observer";
        P: XmlElement;
        Q: XmlElement;
        V: XmlElement;
        S: XmlElement;
        O: XmlElement;
        N: XmlNode;
        Found: Boolean;
    begin
        Initialize();

        P := XmlElement.Create('p');
        Q := XmlElement.Create('q');
        V := XmlElement.Create('a', '', 'x');
        O := XmlElement.Create('b', '', 'x');
        S := V;
        V.Add(XmlElement.Create('c'));
        V.SetAttribute('k', '1');
        Observer.Observe('content changed', FindElement(O, V, S));
        P.Add(V);
        Found := P.GetChildElements().Get(1, N);
        S := N.AsXmlElement();
        Observer.Observe('added to a parent', Format(Found) + ' ' + FindElement(O, V, S));
        Q.Add(V);
        Found := Q.GetChildElements().Get(1, N);
        S := N.AsXmlElement();
        Observer.Observe('added to a second parent', Format(Found) + ' ' + FindElement(O, V, S));
        Found := P.GetChildElements().Get(1, N);
        S := N.AsXmlElement();
        Observer.Observe('read from the first parent', Format(Found) + ' ' + FindElement(O, V, S));
        V.Remove();
        Observer.Observe('removed', FindElement(O, V, V));
        P.Add(V);
        Found := P.GetChildElements().Get(1, N);
        S := N.AsXmlElement();
        Observer.Observe('removed and added again', Format(Found) + ' ' + FindElement(O, V, S));
        Observer.Expect('content changed', 'Yes|2|3|Yes|2');
        Observer.Expect('added to a parent', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('added to a second parent', 'Yes No|0|0|No|3');
        Observer.Expect('read from the first parent', 'Yes Yes|2|3|Yes|2');
        Observer.Expect('removed', 'Yes|2|3|Yes|2');
        Observer.Expect('removed and added again', 'Yes Yes|2|3|Yes|2');
        Observer.Verify();
    end;
}
