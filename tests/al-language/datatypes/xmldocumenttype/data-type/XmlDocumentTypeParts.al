// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmldocumenttype/xmldocumenttype-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: measured on a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: public identifier, system identifier and internal subset of a document type are each absent or present; '' is present; every setter works on every type
// BC versions: 28 (27 and 29 by CI)

codeunit 73002 "XDTP Parts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Dt: XmlDocumentType;
        Got: Text;
        Ret: Boolean;

    // Args: how many arguments Create takes. Empty: pass '' for all but the name.
    local procedure Make(Args: Integer; Empty: Boolean)
    var
        P: Text;
        S: Text;
        I: Text;
    begin
        if not Empty then begin
            P := 'pub';
            S := 'sys';
            I := '<!ENTITY e "v">';
        end;
        case Args of
            1:
                Dt := XmlDocumentType.Create('root');
            2:
                Dt := XmlDocumentType.Create('root', P);
            3:
                Dt := XmlDocumentType.Create('root', P, S);
            4:
                Dt := XmlDocumentType.Create('root', P, S, I);
        end;
    end;

    local procedure Members(): Text
    var
        R: Text;
        i: Integer;
        Ok: Boolean;
    begin
        for i := 1 to 5 do begin
            Got := 'KEEP';
            Ret := false;
            ClearLastError();
            Ok := TryGet(i);
            if not Ok then
                R += ' g' + Format(i) + '=error ' + GetLastErrorText()
            else begin
                R += ' g' + Format(i) + '=ok[' + Got + ']';
                if i < 5 then
                    R += Format(Ret);
            end;
        end;
        exit(R);
    end;

    [TryFunction]
    local procedure TryGet(i: Integer)
    begin
        case i of
            1:
                Ret := Dt.GetName(Got);
            2:
                Ret := Dt.GetPublicId(Got);
            3:
                Ret := Dt.GetSystemId(Got);
            4:
                Ret := Dt.GetInternalSubset(Got);
            5:
                Dt.WriteTo(Got);
        end;
    end;

    // The expected Members() text. '-' is an absent property.
    local procedure Want(Name: Text; P: Text; S: Text; I: Text; Markup: Text): Text
    begin
        exit(' g1=ok[' + Name + ']Yes' + One(2, P) + One(3, S) + One(4, I) + ' g5=ok[<!DOCTYPE ' + Markup + '>]');
    end;

    local procedure One(Index: Integer; Value: Text): Text
    begin
        if Value = '-' then
            exit(' g' + Format(Index) + '=ok[KEEP]No');
        exit(' g' + Format(Index) + '=ok[' + Value + ']Yes');
    end;

    local procedure Check(Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('members', Members());
        Observer.Expect('members', Expected);
        Observer.Verify();
    end;

    local procedure SetOne(Args: Integer; Which: Integer; V: Text; Expected: Text)
    begin
        Make(Args, false);
        case Which of
            1:
                Dt.SetName(V);
            2:
                Dt.SetPublicId(V);
            3:
                Dt.SetSystemId(V);
            4:
                Dt.SetInternalSubset(V);
        end;
        Check(Expected);
    end;

    [Test]
    procedure Create1_NothingPresent()
    begin
        Make(1, false);
        Check(Want('root', '-', '-', '-', 'root '));
    end;

    [Test]
    procedure Create2_PublicPresent()
    begin
        Make(2, false);
        Check(Want('root', 'pub', '-', '-', 'root PUBLIC "pub" ""'));
    end;

    [Test]
    procedure Create3_PublicAndSystemPresent()
    begin
        Make(3, false);
        Check(Want('root', 'pub', 'sys', '-', 'root PUBLIC "pub" "sys"'));
    end;

    [Test]
    procedure Create4_AllPresent()
    begin
        Make(4, false);
        Check(Want('root', 'pub', 'sys', '<!ENTITY e "v">', 'root PUBLIC "pub" "sys"[<!ENTITY e "v">]'));
    end;

    [Test]
    procedure Create2_EmptyPublicIsPresent()
    begin
        Make(2, true);
        Check(Want('root', '', '-', '-', 'root PUBLIC "" ""'));
    end;

    [Test]
    procedure Create3_EmptyIdentifiersArePresent()
    begin
        Make(3, true);
        Check(Want('root', '', '', '-', 'root PUBLIC "" ""'));
    end;

    [Test]
    procedure Create1_SetName()
    begin
        SetOne(1, 1, 'n2', Want('n2', '-', '-', '-', 'n2 '));
    end;

    [Test]
    procedure Create1_SetPublicId()
    begin
        SetOne(1, 2, 'p2', Want('root', 'p2', '-', '-', 'root PUBLIC "p2" ""'));
    end;

    [Test]
    procedure Create1_SetSystemId()
    begin
        SetOne(1, 3, 's2', Want('root', '-', 's2', '-', 'root SYSTEM "s2"'));
    end;

    [Test]
    procedure Create1_SetSubset()
    begin
        SetOne(1, 4, 'i2', Want('root', '-', '-', 'i2', 'root [i2]'));
    end;

    [Test]
    procedure Create1_SetPublicIdEmpty()
    begin
        SetOne(1, 2, '', Want('root', '', '-', '-', 'root PUBLIC "" ""'));
    end;

    [Test]
    procedure Create1_SetSubsetEmpty()
    begin
        SetOne(1, 4, '', Want('root', '-', '-', '', 'root []'));
    end;

    [Test]
    procedure Create2_SetSystemId()
    begin
        SetOne(2, 3, 's2', Want('root', 'pub', 's2', '-', 'root PUBLIC "pub" "s2"'));
    end;

    [Test]
    procedure Create3_SetName()
    begin
        SetOne(3, 1, 'n2', Want('n2', 'pub', 'sys', '-', 'n2 PUBLIC "pub" "sys"'));
    end;

    [Test]
    procedure Create3_SetPublicId()
    begin
        SetOne(3, 2, 'p2', Want('root', 'p2', 'sys', '-', 'root PUBLIC "p2" "sys"'));
    end;

    [Test]
    procedure Create3_SetSubset()
    begin
        SetOne(3, 4, 'i2', Want('root', 'pub', 'sys', 'i2', 'root PUBLIC "pub" "sys"[i2]'));
    end;

    [Test]
    procedure WithStatementCallsGetName()
    var
        N: Text;
    begin
        Make(1, false);
        with Dt do
            GetName(N);
        if N <> 'root' then
            Error('GetName inside with answered [%1]', N);
    end;

    [Test]
    procedure AbsentGetterAsStatementRaises()
    var
        N: Text;
    begin
        Make(1, false);
        asserterror Dt.GetPublicId(N);
        if GetLastErrorText() <> 'Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLMemberNotInitializedException'' was thrown.' then
            Error('unexpected error: %1', GetLastErrorText());
    end;

    [Test]
    procedure TypeReadBackFromADocument()
    var
        Doc: XmlDocument;
        Other: XmlDocumentType;
    begin
        Make(1, false);
        Doc := XmlDocument.Create();
        Doc.Add(Dt);
        Doc.Add(XmlElement.Create('root'));
        Doc.GetDocumentType(Other);
        Dt := Other;
        Check(Want('root', '-', '-', '-', 'root '));
    end;

    [Test]
    procedure TypeThroughXmlNode()
    var
        Node: XmlNode;
    begin
        Make(3, false);
        Node := Dt.AsXmlNode();
        Dt := Node.AsXmlDocumentType();
        Check(Want('root', 'pub', 'sys', '-', 'root PUBLIC "pub" "sys"'));
    end;

    // A type of three arguments with an empty system identifier, made empty by the setter or by Create.
    local procedure CheckEmptySystemId()
    var
        SystemId: Text;
        Written: Text;
    begin
        Dt.WriteTo(Written);
        if Written <> '<!DOCTYPE root PUBLIC "pub" "">' then
            Error('WriteTo gave [%1]', Written);
        if Format(Dt) <> '<!DOCTYPE root PUBLIC "pub" "">' then
            Error('Format gave [%1]', Format(Dt));
        SystemId := 'KEEP';
        Dt.GetSystemId(SystemId);
        if SystemId <> '' then
            Error('GetSystemId gave [%1]', SystemId);
    end;

    [Test]
    procedure Create3_SetSystemIdEmptyIsWrittenEmpty()
    begin
        Dt := XmlDocumentType.Create('root', 'pub', 'sys');
        Dt.SetSystemId('');
        CheckEmptySystemId();
    end;

    [Test]
    procedure Create3_EmptySystemIdArgumentIsWrittenEmpty()
    begin
        Dt := XmlDocumentType.Create('root', 'pub', '');
        CheckEmptySystemId();
    end;
}
