// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 94750-94774
// Probe: al-runner issue 10599. Observed on BC 28.5 (Linux container); a word into an Integer key was observed on BC 27.5 too.
// Facts: A Rename argument that does not convert to its key type, direct and inside OnModify and OnRename.
// BC versions: 27, 28, 29

table 94756 "LT EXR Int Key"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 94757 "LT EXR Code Key"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Code[10]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

table 94758 "LT EXR Outer"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Target; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnModify()
    begin
        Inner();
    end;

    trigger OnRename()
    begin
        Inner();
    end;

    local procedure Inner()
    var
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        Word: Text;
        Long: Text;
    begin
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        case Target of
            1:
                begin
                    IntKey.Get(1);
                    IntKey.Rename(Word);
                end;
            2:
                begin
                    CodeKey.Get('A');
                    CodeKey.Rename(Long);
                end;
        end;
    end;
}

codeunit 94774 "LT EXR Rename"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    // CLAIM: Record.Rename with a word into an Integer key.
    [Test]
    procedure Rename_Record_WordIntoInteger()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        IntKey.Get(1);
        asserterror IntKey.Rename(Word);
        Rec('rename', false, '');
#if BC28PLUS
        Observer.Expect('rename', 'Evaluate:Format | The value "<redacted>" can''t be evaluated into type Integer. | The value "abc" can''t be evaluated into type Integer.');
#else
        Observer.Expect('rename', 'NotSupportedType | The type NavInteger is unknown. | The type NavInteger is unknown.');
#endif
        Observer.Verify();
    end;





    // CLAIM: Record.Rename with a too long text into a Code key.
    [Test]
    procedure Rename_Record_LongTextIntoCode()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        CodeKey.Get('A');
        asserterror CodeKey.Rename(Long);
        Rec('rename', false, '');
        Observer.Expect('rename', 'StringLengthExceeded | The length of the string is 16, but it must be less than or equal to 10 characters. Value: <redacted> | The length of the string is 16, but it must be less than or equal to 10 characters. Value: abcdefghijklmnop');
        Observer.Verify();
    end;





    // CLAIM: RecordRef.Rename with a word into an Integer key.
    [Test]
    procedure Rename_RecordRef_WordIntoInteger()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        IntKey.Get(1);
        R.GetTable(IntKey);
        asserterror R.Rename(Word);
        Rec('rename', false, '');
#if BC28PLUS
        Observer.Expect('rename', 'Evaluate:Format | The value "<redacted>" can''t be evaluated into type Integer. | The value "abc" can''t be evaluated into type Integer.');
#else
        Observer.Expect('rename', 'NotSupportedType | The type NavInteger is unknown. | The type NavInteger is unknown.');
#endif
        Observer.Verify();
    end;





    // CLAIM: RecordRef.Rename with a too long text into a Code key.
    [Test]
    procedure Rename_RecordRef_LongTextIntoCode()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        CodeKey.Get('A');
        R.GetTable(CodeKey);
        asserterror R.Rename(Long);
        Rec('rename', false, '');
        Observer.Expect('rename', 'StringLengthExceeded | The length of the string is 16, but it must be less than or equal to 10 characters. Value: <redacted> | The length of the string is 16, but it must be less than or equal to 10 characters. Value: abcdefghijklmnop');
        Observer.Verify();
    end;





    // CLAIM: Record.Rename with a word into an Integer key inside OnModify run by Record.Modify(true).
    [Test]
    procedure Rename_InOnModify_ByRecord_WordIntoInteger()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 1;
        asserterror Outer.Modify(true);
        Rec('rename', false, '');
#if BC28PLUS
        Observer.Expect('rename', 'Evaluate:Format | The value "<redacted>" can''t be evaluated into type Integer. | The value "abc" can''t be evaluated into type Integer.');
#else
        Observer.Expect('rename', 'NotSupportedType | The type NavInteger is unknown. | The type NavInteger is unknown.');
#endif
        Observer.Verify();
    end;





    // CLAIM: The same inside OnModify run by RecordRef.Modify(true).
    [Test]
    procedure Rename_InOnModify_ByRecordRef_WordIntoInteger()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 1;
        R.GetTable(Outer);
        asserterror R.Modify(true);
        Rec('rename', false, '');
#if BC28PLUS
        Observer.Expect('rename', 'Evaluate:Format | The value "<redacted>" can''t be evaluated into type Integer. | The value "abc" can''t be evaluated into type Integer.');
#else
        Observer.Expect('rename', 'NotSupportedType | The type NavInteger is unknown. | The type NavInteger is unknown.');
#endif
        Observer.Verify();
    end;





    // CLAIM: Record.Rename with a word into an Integer key inside OnRename run by Record.Rename.
    [Test]
    procedure Rename_InOnRename_ByRecord_WordIntoInteger()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 1;
        Outer.Modify(false);
        Commit();
        Outer.Get(1);
        asserterror Outer.Rename(2);
        Rec('rename', false, '');
#if BC28PLUS
        Observer.Expect('rename', 'Evaluate:Format | The value "<redacted>" can''t be evaluated into type Integer. | The value "abc" can''t be evaluated into type Integer.');
#else
        Observer.Expect('rename', 'NotSupportedType | The type NavInteger is unknown. | The type NavInteger is unknown.');
#endif
        Observer.Verify();
    end;





    // CLAIM: The same inside OnRename run by RecordRef.Rename.
    [Test]
    procedure Rename_InOnRename_ByRecordRef_WordIntoInteger()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 1;
        Outer.Modify(false);
        Commit();
        Outer.Get(1);
        R.GetTable(Outer);
        asserterror R.Rename(2);
        Rec('rename', false, '');
#if BC28PLUS
        Observer.Expect('rename', 'Evaluate:Format | The value "<redacted>" can''t be evaluated into type Integer. | The value "abc" can''t be evaluated into type Integer.');
#else
        Observer.Expect('rename', 'NotSupportedType | The type NavInteger is unknown. | The type NavInteger is unknown.');
#endif
        Observer.Verify();
    end;





    // CLAIM: Record.Rename with a too long text into a Code key inside OnModify run by Record.Modify(true).
    [Test]
    procedure Rename_InOnModify_ByRecord_LongTextIntoCode()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 2;
        asserterror Outer.Modify(true);
        Rec('rename', false, '');
        Observer.Expect('rename', 'StringLengthExceeded | The length of the string is 16, but it must be less than or equal to 10 characters. Value: <redacted> | The length of the string is 16, but it must be less than or equal to 10 characters. Value: abcdefghijklmnop');
        Observer.Verify();
    end;





    // CLAIM: The same inside OnModify run by RecordRef.Modify(true).
    [Test]
    procedure Rename_InOnModify_ByRecordRef_LongTextIntoCode()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 2;
        R.GetTable(Outer);
        asserterror R.Modify(true);
        Rec('rename', false, '');
        Observer.Expect('rename', 'StringLengthExceeded | The length of the string is 16, but it must be less than or equal to 10 characters. Value: <redacted> | The length of the string is 16, but it must be less than or equal to 10 characters. Value: abcdefghijklmnop');
        Observer.Verify();
    end;





    // CLAIM: Record.Rename with a too long text into a Code key inside OnRename run by Record.Rename.
    [Test]
    procedure Rename_InOnRename_ByRecord_LongTextIntoCode()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 2;
        Outer.Modify(false);
        Commit();
        Outer.Get(1);
        asserterror Outer.Rename(2);
        Rec('rename', false, '');
        Observer.Expect('rename', 'StringLengthExceeded | The length of the string is 16, but it must be less than or equal to 10 characters. Value: <redacted> | The length of the string is 16, but it must be less than or equal to 10 characters. Value: abcdefghijklmnop');
        Observer.Verify();
    end;





    // CLAIM: The same inside OnRename run by RecordRef.Rename.
    [Test]
    procedure Rename_InOnRename_ByRecordRef_LongTextIntoCode()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
        R: RecordRef;
        Word: Text;
        Long: Text;
    begin
        Clear(Observer);
        Seed();
        Word := 'abc';
        Long := 'abcdefghijklmnop';
        Outer.Get(1);
        Outer.Target := 2;
        Outer.Modify(false);
        Commit();
        Outer.Get(1);
        R.GetTable(Outer);
        asserterror R.Rename(2);
        Rec('rename', false, '');
        Observer.Expect('rename', 'StringLengthExceeded | The length of the string is 16, but it must be less than or equal to 10 characters. Value: <redacted> | The length of the string is 16, but it must be less than or equal to 10 characters. Value: abcdefghijklmnop');
        Observer.Verify();
    end;





    local procedure Seed()
    var
        Outer: Record "LT EXR Outer";
        IntKey: Record "LT EXR Int Key";
        CodeKey: Record "LT EXR Code Key";
    begin
        Outer.DeleteAll();
        IntKey.DeleteAll();
        CodeKey.DeleteAll();
        Outer.Id := 1;
        Outer.Insert();
        IntKey.Id := 1;
        IntKey.Insert();
        CodeKey.Id := 'A';
        CodeKey.Insert();
        Commit();
    end;

    local procedure Rec(N: Text; Ok: Boolean; Info: Text)
    begin
        if Ok then
            Observer.Observe(N, 'ok ' + Info)
        else
            Observer.Observe(N, GetLastErrorCode() + ' | ' + GetLastErrorText(true) + ' | ' + GetLastErrorText());
        ClearLastError();
    end;
}
