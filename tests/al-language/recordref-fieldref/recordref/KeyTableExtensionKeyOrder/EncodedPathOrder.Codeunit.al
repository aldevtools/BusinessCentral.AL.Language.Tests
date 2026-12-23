// Probe (AL Runner issue 10802). The keys that the table extensions of one app add come in the order of the extensions'
// source paths as the compiled package stores them: percent-encoded, compared byte by byte. Each cell has two files.
codeunit 74760 "LT KEO Encoded Path Order"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Rows(TableNo: Integer): Text
    var
        KeyRow: Record "Key";
        Found: Text;
    begin
        KeyRow.SetRange(TableNo, TableNo);
        if KeyRow.FindSet() then
            repeat
                Found += StrSubstNo('%1=%2;', KeyRow."No.", KeyRow."Key");
            until KeyRow.Next() = 0;
        exit(Found);
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Auml()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Auml"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Eacute()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Eacute"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Sharps()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Sharps"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_NaCase()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO NaCase"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Folder()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Folder"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Cyrillic()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Cyrillic"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Dotless()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Dotless"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Surrogate()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Surrogate"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Brace()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Brace"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_HashDollar()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO HashDollar"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Caret()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Caret"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_UmlHyphen()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO UmlHyphen"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_UmlBang()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO UmlBang"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_UmlDollar()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO UmlDollar"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_SpaceHash()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO SpaceHash"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_BraceUml()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO BraceUml"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Percent()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Percent"), 'rows of the Key table');
    end;

    [Test]
    procedure KeysComeInEncodedPathOrder_Backtick()
    begin
        Assert.AreEqual('1=Id;2=First;3=Second;4=$systemId;', Rows(Database::"LT KEO Backtick"), 'rows of the Key table');
    end;
}
