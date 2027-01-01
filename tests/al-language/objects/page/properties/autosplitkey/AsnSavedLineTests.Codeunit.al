// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autosplitkey-property
// Scope: in-scope
// Fixtures used: ASN Row, ASN Line, ASN Head, ASN List, ASN Card, ASN Page Steps; shared Assert (60021)
// local object: the pages set AutoSplitKey and the step runner commits.
// BC versions: 27.5+
// Probe: written against BC 28.5.
// A saved line keeps its place between its old neighbors while the page keeps its rows (GoToKey, GoToRecord). SetFilter,
// a host moved away and back, and every host action make the page list its rows again: then the line's neighbors are those
// of its stored number.
// Each test runs one list of steps through "ASN Page Steps" (see its summary for the notation) and asserts what BC noted
// and the rows stored at the end.

codeunit 94407 "ASN Numbering Saved Line"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Last See New Name=n2',
            'at=20/b | 10:a 20:b 25:n1 10020:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Filter_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Filter=X See New Name=n2',
            'at=10/a | 10:a 15:n2 20:b 25:n1');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Filter_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Filter=X Last See New Name=n2',
            'at=25/n1 | 10:a 20:b 25:n1 10025:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Last_Filter_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Last Filter=X Last See New Name=n2',
            'at=25/n1 | 10:a 20:b 25:n1 10025:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Filter_Key25_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Filter=X Key=25 See New Name=n2',
            'at=25/n1 | 10:a 20:b 25:n1 10025:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Key20_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Key=20 See New Name=n2',
            'at=20/b | 10:a 20:b 25:n1 10020:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Key20_Key25_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Key=20 Key=25 See New Name=n2',
            'at=25/n1 !New The line cannot be split. [TestWrapped] | 10:a 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Key10_Key25_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Key=10 Key=25 See New Name=n2',
            'at=25/n1 !New The line cannot be split. [TestWrapped] | 10:a 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_Rec20_Rec25_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Rec=20 Rec=25 See New Name=n2',
            'at=25/n1 !New The line cannot be split. [TestWrapped] | 10:a 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Last See New Name=n2',
            'at=20/b | 10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Filter_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Filter=X See New Name=n2',
            'at=10/a | 10:a 12:n2 15:n1 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Filter_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Filter=X Last See New Name=n2',
            'at=20/b | 10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Last_Filter_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Last Filter=X Last See New Name=n2',
            'at=20/b | 10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Filter_Key15_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Filter=X Key=15 See New Name=n2',
            'at=15/n1 | 10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Key20_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Key=20 See New Name=n2',
            'at=20/b | 10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Key20_Key15_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Key=20 Key=15 See New Name=n2',
            'at=15/n1 | 10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Key10_Key15_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Key=10 Key=15 See New Name=n2',
            'at=15/n1 | 10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_Rec20_Rec15_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Rec=20 Rec=15 See New Name=n2',
            'at=15/n1 | 10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_New_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10:a 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_New_Filter_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Filter=X See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10:a 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_New_Filter_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Filter=X Last See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10:a 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No25_Type_Tag_New_Key25_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Key=25 See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | 10:a 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_New_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New See New Name=n2',
            'at=0/ | 10:a 15:n1 17:n2 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_New_Filter_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Filter=X See New Name=n2',
            'at=10/a | 10:a 12:n2 15:n1 20:b');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_New_Filter_Last_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Filter=X Last See New Name=n2',
            'at=20/b | 10:a 15:n1 20:b 10020:n2');
    end;

    [Test]
    procedure List_Rows10_20_First_New_No15_Type_Tag_New_Key15_Look_New_TypeAgain()
    begin
        Check('List', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Key=15 See New Name=n2',
            'at=15/n1 | 10:a 15:n1 16:n2 20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Last See New Name=n2',
            'at=20/b | H1/10:a H1/20:b H1/25:n1 H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Filter_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Filter=X See New Name=n2',
            'at=10/a | H1/10:a H1/15:n2 H1/20:b H1/25:n1');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Filter_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Filter=X Last See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Last_Filter_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Last Filter=X Last See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Filter_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Filter=X Key=25 See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Key20_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Key=20 See New Name=n2',
            'at=20/b | H1/10:a H1/20:b H1/25:n1 H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Key20_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Key=20 Key=25 See New Name=n2',
            'at=25/n1 !New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Key10_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Key=10 Key=25 See New Name=n2',
            'at=25/n1 !New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_Rec20_Rec25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Rec=20 Rec=25 See New Name=n2',
            'at=25/n1 !New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Last See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Filter_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Filter=X See New Name=n2',
            'at=10/a | H1/10:a H1/12:n2 H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Filter_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Filter=X Last See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Last_Filter_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Last Filter=X Last See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Filter_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Filter=X Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Key20_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Key=20 See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Key20_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Key=20 Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Key10_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Key=10 Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_Rec20_Rec15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Rec=20 Rec=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_Filter_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Filter=X See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_Filter_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Filter=X Last See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Key=25 See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New See New Name=n2',
            'at=0/ | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_Filter_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Filter=X See New Name=n2',
            'at=10/a | H1/10:a H1/12:n2 H1/15:n1 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_Filter_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Filter=X Last See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/16:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HeadH2_HeadH1_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Head=H2 Head=H1 See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HeadH2_HeadH1_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Head=H2 Head=H1 Last See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HeadH2_HeadH1_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Head=H2 Head=H1 Key=25 See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HostNothing_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Host=Nothing See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HostUpdate_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Host=Update See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HostUpdateSave_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Host=UpdateSave See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HostNothing_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Host=Nothing Key=25 See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HostUpdate_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Host=Update Key=25 See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_HostUpdateSave_Key25_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X Host=UpdateSave Key=25 See New Name=n2',
            'at=25/n1 | H1/10:a H1/20:b H1/25:n1 H1/10025:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_HostNothing_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Host=Nothing See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_HostUpdate_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Host=Update See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_HeadH2_HeadH1_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Head=H2 Head=H1 See New Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_HostNothing_Look_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Host=Nothing See Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_HostUpdate_Look_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Host=Update See Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No25_Type_Tag_New_HostUpdateSave_Look_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=25 Name=n1 Tag=X New Host=UpdateSave See Name=n2',
            '!New The line cannot be split. [TestWrapped] | H1/10:a H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HeadH2_HeadH1_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Head=H2 Head=H1 See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HeadH2_HeadH1_Last_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Head=H2 Head=H1 Last See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HeadH2_HeadH1_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Head=H2 Head=H1 Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HostNothing_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Host=Nothing See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HostUpdate_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Host=Update See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HostUpdateSave_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Host=UpdateSave See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HostNothing_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Host=Nothing Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HostUpdate_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Host=Update Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_HostUpdateSave_Key15_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X Host=UpdateSave Key=15 See New Name=n2',
            'at=15/n1 | H1/10:a H1/15:n1 H1/17:n2 H1/20:b');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_HostNothing_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Host=Nothing See New Name=n2',
            'at=0/ | H1/10:a H1/15:n1 H1/20:b H1/20020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_HostUpdate_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Host=Update See New Name=n2',
            'at=0/ | H1/10:a H1/15:n1 H1/20:b H1/20020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_HeadH2_HeadH1_Look_New_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Head=H2 Head=H1 See New Name=n2',
            'at=20/b | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_HostNothing_Look_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Host=Nothing See Name=n2',
            'at=0/ | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_HostUpdate_Look_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Host=Update See Name=n2',
            'at=0/ | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    [Test]
    procedure Card_Rows10_20_First_New_No15_Type_Tag_New_HostUpdateSave_Look_TypeAgain()
    begin
        Check('Card', '10:a:X 20:b:X', 'First New No=15 Name=n1 Tag=X New Host=UpdateSave See Name=n2',
            'at=0/ | H1/10:a H1/15:n1 H1/20:b H1/10020:n2');
    end;

    local procedure Check(Kind: Text; Seed: Text; Steps: Text; Expected: Text)
    var
        PageSteps: Codeunit "ASN Page Steps";
    begin
        Assert.AreEqual(Expected, PageSteps.Run(Kind, Seed, Steps), Steps);
    end;
}
