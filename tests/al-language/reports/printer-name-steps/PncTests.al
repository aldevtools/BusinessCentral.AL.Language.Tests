// One cell per test: what a GetFilename listener gets for a record run, a caption and a language.
// Log: C=Caption|F=FileName|N=ReportRecordRef.Number; for an open reference also GetFilters, fields 1 and 2, RecordId,
// GetView(false), IsTemporary and MarkedOnly.
// Not measured: a caption with a backslash, SaveAs, Word layouts, a shown request page, translation files,
// ProcessingOnly reports, a temporary record after ChangeCompany, languages other than 1033, 1031 and 1036.

codeunit 52317 "Test PNC Cells"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PNC Log";
        Sw: Codeunit "PNC Switch";
        Listener: Codeunit "PNC Listener";
        FileOnly: Codeunit "PNC FileOnly Listener";
        Binder: Codeunit "PNC Forward Binder";
        CompanyListener: Codeunit "PNC Company Listener";

    local procedure Setup(Rows: Integer)
    var
        Row: Record "PNC Row";
        Other: Record "PNC Other";
        I: Integer;
    begin
        GlobalLanguage(1033);
        Sw.Set('');
        Row.DeleteAll();
        Other.DeleteAll();
        for I := 1 to Rows do begin
            Row."No." := I;
            Row.Txt := CopyStr('abc', I, 1);
            Row.Insert();
            Other."No." := I;
            Other.Txt := CopyStr('xyz', I, 1);
            Other.Insert();
        end;
        Commit();
        Log.Clear();
    end;

    local procedure Listen()
    begin
        UnbindAll();
        BindSubscription(Listener);
    end;

    local procedure UnbindAll()
    begin
        if UnbindSubscription(Listener) then;
        if UnbindSubscription(FileOnly) then;
        if UnbindSubscription(Binder) then;
        Binder.Release();
        if UnbindSubscription(CompanyListener) then;
    end;

    local procedure OtherCompany(): Text[30]
    begin
        exit('LT PNC OTHER');
    end;

    // One row in the session's company (No. 1), the rows 2 and 3 in another one; no Commit, so the company goes with the test.
    local procedure SetupCompanies()
    var
        Company: Record Company;
        Row: Record "PNC Row";
        There: Record "PNC Row";
    begin
        if not Company.Get(OtherCompany()) then begin
            Company.Init();
            Company.Name := OtherCompany();
            Company.Insert();
        end;
        Row.DeleteAll();
        Row."No." := 1;
        Row.Insert();
        There.ChangeCompany(OtherCompany());
        There.DeleteAll();
        There."No." := 2;
        There.Insert();
        There."No." := 3;
        There.Insert();
        GlobalLanguage(1033);
        Sw.Set('');
        UnbindAll();
        Log.Clear();
        BindSubscription(CompanyListener);
    end;

    [Test]
    procedure E_OpenOwnName()
    var
        Ref: RecordRef;
    begin
        SetupCompanies();
        Ref.Open(Database::"PNC Row", false, CompanyName());
        Report.Execute(62744, '', Ref);
        Done('Co=own|1=0|first=1|Count=1;');
    end;

    [Test]
    procedure E_OpenOther()
    var
        Ref: RecordRef;
    begin
        SetupCompanies();
        Ref.Open(Database::"PNC Row", false, OtherCompany());
        Report.Execute(62744, '', Ref);
        Done('Co=other|1=0|first=2|Count=2;');
    end;

    [Test]
    procedure E_DupOther()
    var
        Ref: RecordRef;
        Ref2: RecordRef;
    begin
        SetupCompanies();
        Ref.Open(Database::"PNC Row", false, OtherCompany());
        Ref2 := Ref.Duplicate();
        Report.Execute(62744, '', Ref2);
        Done('Co=other|1=0|first=2|Count=2;');
    end;

    [Test]
    procedure E_VarOther()
    var
        Ref: RecordRef;
        V: Variant;
    begin
        SetupCompanies();
        Ref.Open(Database::"PNC Row", false, OtherCompany());
        V := Ref;
        Report.Execute(62744, '', V);
        Done('Co=other|1=0|first=2|Count=2;');
    end;

    [Test]
    procedure E_GetTableChg()
    var
        Row: Record "PNC Row";
        Ref: RecordRef;
    begin
        SetupCompanies();
        Row.ChangeCompany(OtherCompany());
        Row.FindFirst();
        Ref.GetTable(Row);
        Report.Execute(62744, '', Ref);
        Done('Co=other|1=2|first=2|Count=2;');
    end;

    [Test]
    procedure E_GetTableChgOwn()
    var
        Row: Record "PNC Row";
        Ref: RecordRef;
    begin
        SetupCompanies();
        Row.ChangeCompany(CompanyName());
        Row.FindFirst();
        Ref.GetTable(Row);
        Report.Execute(62744, '', Ref);
        Done('Co=own|1=1|first=1|Count=1;');
    end;

    [Test]
    procedure R_ChgRun()
    var
        Row: Record "PNC Row";
    begin
        SetupCompanies();
        Row.ChangeCompany(OtherCompany());
        Report.Run(62744, false, false, Row);
        Done('Co=other|1=0|first=2|Count=2;');
    end;

    [Test]
    procedure R_ChgModal()
    var
        Row: Record "PNC Row";
    begin
        SetupCompanies();
        Row.ChangeCompany(OtherCompany());
        Report.RunModal(62744, false, false, Row);
        Done('Co=other|1=0|first=2|Count=2;');
    end;

    [Test]
    procedure E_ChgRec()
    var
        Row: Record "PNC Row";
    begin
        SetupCompanies();
        Row.ChangeCompany(OtherCompany());
        Report.Execute(62744, '', Row);
        Done('Co=other|1=0|first=2|Count=2;');
    end;

    [Test]
    procedure R_SetTableOther()
    var
        Row: Record "PNC Row";
        Ref: RecordRef;
    begin
        SetupCompanies();
        Ref.Open(Database::"PNC Row", false, OtherCompany());
        Ref.FindFirst();
        Ref.SetTable(Row);
        Report.Run(62744, false, false, Row);
        Done('Co=own|1=2|first=1|Count=1;');
    end;

    local procedure Done(Expected: Text)
    var
        Got: Text;
    begin
        UnbindAll();
        GlobalLanguage(1033);
        Sw.Set('');
        Got := Log.Get();
        Assert.AreEqual(Expected, Got, 'What the GetFilename listener and the run showed');
    end;

    // The log of a run without a record argument.
    local procedure Cap(Caption: Text): Text
    begin
        exit(StrSubstNo('C=%1|F=%1.pdf|N=0;', Caption));
    end;

    // The log of a run with a record of "PNC Row" that is neither temporary nor marked only.
    local procedure Rec(Caption: Text; Filters: Text; No: Text; Txt: Text; ViewTail: Text): Text
    begin
        exit(StrSubstNo('C=%1|F=%1.pdf|N=62744;G=%2|1=%3|2=%4;', Caption, Filters, No, Txt) +
          StrSubstNo('R=PNC Row: %1|V=VERSION(1) SORTING(%2;T=No|M=No;', No, ViewTail));
    end;

    local procedure TooLong(Length: Integer): Text
    begin
        exit(StrSubstNo(
          'ERR=The length of the string is %1, but it must be less than or equal to 250 characters. Value: %2...;', Length,
          'A123456789B123456789C123456789D123456789E123456789F123456789G123456789H123456789I123456789J123456789' +
          'K123456789L123456789M123456789N123456789O123456789P123456789Q123456789R123456789S123456789T123456789'));
    end;

    [TryFunction]
    local procedure TryRun(ReportId: Integer)
    begin
        Report.Run(ReportId, false, false);
    end;

    local procedure Plain(ReportId: Integer)
    begin
        if not TryRun(ReportId) then
            Log.Add('ERR=' + GetLastErrorText());
    end;

    local procedure RunRec(ReportId: Integer; var Row: Record "PNC Row")
    begin
        Listen();
        Report.Run(ReportId, false, false, Row);
    end;

    [Test]
    procedure R_Open()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '0', '', 'Field1)'));
    end;

    [Test]
    procedure R_Flt()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.SetRange("No.", 2, 3);
        RunRec(62744, Row);
        Done(Rec('PNC Base', 'No.: 2..3', '0', '', 'Field1) WHERE(Field1=1(2..3))'));
    end;

    [Test]
    procedure R_First()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindFirst();
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '1', 'a', 'Field1)'));
    end;

    [Test]
    procedure R_Last()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindLast();
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '3', 'c', 'Field1)'));
    end;

    [Test]
    procedure R_Next()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindSet();
        Row.Next();
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure R_Get()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure R_Typed()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row."No." := 2;
        Row.Txt := 'typed';
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '2', 'typed', 'Field1)'));
    end;

    [Test]
    procedure R_Changed()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        Row.Txt := 'changed';
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '2', 'changed', 'Field1)'));
    end;

    [Test]
    procedure R_Absent()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row."No." := 9;
        Row.Txt := 'none';
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '9', 'none', 'Field1)'));
    end;

    [Test]
    procedure R_TypedNoRows()
    var
        Row: Record "PNC Row";
    begin
        Setup(0);
        Row."No." := 9;
        Row.Txt := 'none';
        Listen();
        asserterror Report.Run(62744, false, false, Row);
        Log.Add('ERR=' + GetLastErrorText());
        Done(Rec('PNC Base', '', '9', 'none', 'Field1)') +
          'ERR=The report couldn’t be generated, because it was empty. Adjust your filters and try again.;');
    end;

    [Test]
    procedure R_FltLast()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.SetRange("No.", 1, 2);
        Row.FindLast();
        RunRec(62744, Row);
        Done(Rec('PNC Base', 'No.: 1..2', '2', 'b', 'Field1) WHERE(Field1=1(1..2))'));
    end;

    [Test]
    procedure R_FltTxtFirst()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.SetFilter(Txt, 'b|c');
        Row.FindFirst();
        RunRec(62744, Row);
        Done(Rec('PNC Base', 'Txt: b|c', '2', 'b', 'Field1) WHERE(Field2=1(b|c))'));
    end;

    [Test]
    procedure R_Key()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.SetCurrentKey(Txt);
        Row.FindFirst();
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '1', 'a', 'Field2)'));
    end;

    [Test]
    procedure R_Descending()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Ascending(false);
        Row.FindFirst();
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '3', 'c', 'Field1) ORDER(1)'));
    end;

    [Test]
    procedure R_Group2()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FilterGroup(2);
        Row.SetRange("No.", 2, 3);
        Row.FilterGroup(0);
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '0', '', 'Field1)'));
    end;

    [Test]
    procedure R_Marked()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        RunRec(62744, Row);
        Done('C=PNC Base|F=PNC Base.pdf|N=62744;G=Marked: Yes|1=2|2=b;R=PNC Row: 2|V=VERSION(1) SORTING(Field1);T=No|M=Yes;');
    end;

    [Test]
    procedure R_Temp()
    var
        Row: Record "PNC Row" temporary;
    begin
        Setup(3);
        Row."No." := 7;
        Row.Txt := 'temp';
        Row.Insert();
        Listen();
        Report.Run(62744, false, false, Row);
        Done('C=PNC Base|F=PNC Base.pdf|N=62744;G=|1=7|2=temp;R=PNC Row: 7|V=VERSION(1) SORTING(Field1);T=Yes|M=No;');
    end;

    [Test]
    procedure R_OtherTable()
    var
        Other: Record "PNC Other";
    begin
        Setup(3);
        Other.Get(2);
        Listen();
        asserterror Report.Run(62744, false, false, Other);
        Log.Add('ERR=' + GetLastErrorText());
        Done('ERR=The PNC Base report does not have a DataItem that uses the table (Table 62745 PNC Other) specified ' +
          'in the function SetTableView.;');
    end;

    [Test]
    procedure R_DivFilter()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindFirst();
        RunRec(62745, Row);
        Done(Rec('PNC Div Filter', '', '1', 'a', 'Field1)'));
    end;

    [Test]
    procedure R_DivFilterRecFlt()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.SetRange("No.", 1, 2);
        RunRec(62745, Row);
        Done(Rec('PNC Div Filter', 'No.: 1..2', '0', '', 'Field1) WHERE(Field1=1(1..2))'));
    end;

    [Test]
    procedure R_DivSort()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindFirst();
        RunRec(62746, Row);
        Done(Rec('PNC Div Sort', '', '1', 'a', 'Field1)'));
    end;

    [Test]
    procedure R_DivBoth()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindFirst();
        RunRec(62747, Row);
        Done(Rec('PNC Div Both', '', '1', 'a', 'Field1)'));
    end;

    [Test]
    procedure R_InitRange()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindFirst();
        Sw.Set('range');
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '1', 'a', 'Field1)'));
    end;

    [Test]
    procedure R_InitRangeRecFlt()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.SetRange("No.", 1, 2);
        Sw.Set('range');
        RunRec(62744, Row);
        Done(Rec('PNC Base', 'No.: 1..2', '0', '', 'Field1) WHERE(Field1=1(1..2))'));
    end;

    [Test]
    procedure R_TwoItems()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        RunRec(62748, Row);
        Done(Rec('PNC Two Items', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure R_Extended()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        RunRec(62749, Row);
        Done(Rec('PNC Extended', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure R_VarViewThenRunRec()
    var
        Row: Record "PNC Row";
        View: Record "PNC Row";
        Rep: Report "PNC Base";
    begin
        Setup(3);
        View.SetRange("No.", 3);
        Rep.SetTableView(View);
        Row.Get(2);
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure R_Modal()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        Listen();
        Report.RunModal(62744, false, false, Row);
        Done(Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure R_ModalFlt()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.SetRange("No.", 2, 3);
        Row.FindFirst();
        Listen();
        Report.RunModal(62744, false, false, Row);
        Done(Rec('PNC Base', 'No.: 2..3', '2', 'b', 'Field1) WHERE(Field1=1(2..3))'));
    end;

    [Test]
    procedure V_Run()
    var
        Rep: Report "PNC Base";
    begin
        Setup(3);
        Listen();
        Rep.UseRequestPage(false);
        Rep.Run();
        Done(Cap('PNC Base'));
    end;

    [Test]
    procedure V_ViewRun()
    var
        Row: Record "PNC Row";
        Rep: Report "PNC Base";
    begin
        Setup(3);
        Row.SetRange("No.", 2, 3);
        Row.FindFirst();
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Listen();
        Rep.Run();
        Done(Cap('PNC Base'));
    end;

    [Test]
    procedure V_ViewRunModal()
    var
        Row: Record "PNC Row";
        Rep: Report "PNC Base";
    begin
        Setup(3);
        Row.SetRange("No.", 2, 3);
        Row.FindFirst();
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Listen();
        Rep.RunModal();
        Done(Cap('PNC Base'));
    end;

    [Test]
    procedure E_Rec()
    var
        Row: Record "PNC Row";
        Ref: RecordRef;
    begin
        Setup(3);
        Row.Get(2);
        Ref.GetTable(Row);
        Listen();
        Report.Execute(62744, '', Ref);
        Done(Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure E_RecOpen()
    var
        Ref: RecordRef;
    begin
        Setup(3);
        Ref.Open(Database::"PNC Row");
        Listen();
        Report.Execute(62744, '', Ref);
        Done(Rec('PNC Base', '', '0', '', 'Field1)'));
    end;

    [Test]
    procedure E_RecFlt()
    var
        Row: Record "PNC Row";
        Ref: RecordRef;
    begin
        Setup(3);
        Row.SetRange("No.", 2, 3);
        Row.FindLast();
        Ref.GetTable(Row);
        Listen();
        Report.Execute(62744, '', Ref);
        Done(Rec('PNC Base', 'No.: 2..3', '3', 'c', 'Field1) WHERE(Field1=1(2..3))'));
    end;

    [Test]
    procedure E_NoRec()
    begin
        Setup(3);
        Listen();
        Report.Execute(62744, '');
        Done(Cap('PNC Base'));
    end;

    // Caption cells: report variant x session language, the language set by the test or by the report.
    local procedure CaptionCell(ReportId: Integer; Language: Integer; Mode: Text)
    begin
        Setup(3);
        Listen();
        GlobalLanguage(Language);
        Sw.Set(Mode);
        Plain(ReportId);
    end;

    [Test]
    procedure C_None_1033()
    begin
        CaptionCell(62750, 1033, '');
        Done(Cap('PNC NoCap'));
    end;

    [Test]
    procedure C_None_1031()
    begin
        CaptionCell(62750, 1031, '');
        Done(Cap('PNC NoCap'));
    end;

    [Test]
    procedure C_None_1036()
    begin
        CaptionCell(62750, 1036, '');
        Done(Cap('PNC NoCap'));
    end;

    [Test]
    procedure C_None_Glob()
    begin
        CaptionCell(62750, 1033, 'glob');
        Done(Cap('PNC NoCap'));
    end;

    [Test]
    procedure C_None_Curr()
    begin
        CaptionCell(62750, 1033, 'curr');
        Done(Cap('PNC NoCap'));
    end;

    [Test]
    procedure C_Cap_1033()
    begin
        CaptionCell(62751, 1033, '');
        Done(Cap('PNC Cap Text'));
    end;

    [Test]
    procedure C_Cap_1031()
    begin
        CaptionCell(62751, 1031, '');
        Done(Cap('PNC Cap Text'));
    end;

    [Test]
    procedure C_Cap_1036()
    begin
        CaptionCell(62751, 1036, '');
        Done(Cap('PNC Cap Text'));
    end;

    [Test]
    procedure C_Cap_Glob()
    begin
        CaptionCell(62751, 1033, 'glob');
        Done(Cap('PNC Cap Text'));
    end;

    [Test]
    procedure C_Cap_Curr()
    begin
        CaptionCell(62751, 1033, 'curr');
        Done(Cap('PNC Cap Text'));
    end;

    [Test]
    procedure C_MLEnu_1033()
    begin
        CaptionCell(62752, 1033, '');
        Done(Cap('PNC Enu only'));
    end;

    [Test]
    procedure C_MLEnu_1031()
    begin
        CaptionCell(62752, 1031, '');
        Done(Cap('PNC Enu only'));
    end;

    [Test]
    procedure C_MLEnu_1036()
    begin
        CaptionCell(62752, 1036, '');
        Done(Cap('PNC Enu only'));
    end;

    [Test]
    procedure C_MLEnu_Glob()
    begin
        CaptionCell(62752, 1033, 'glob');
        Done(Cap('PNC Enu only'));
    end;

    [Test]
    procedure C_MLEnu_Curr()
    begin
        CaptionCell(62752, 1033, 'curr');
        Done(Cap('PNC Enu only'));
    end;

    [Test]
    procedure C_MLTwo_1033()
    begin
        CaptionCell(62753, 1033, '');
        Done(Cap('PNC Enu two'));
    end;

    [Test]
    procedure C_MLTwo_1031()
    begin
        CaptionCell(62753, 1031, '');
        Done(Cap('PNC Deu two'));
    end;

    [Test]
    procedure C_MLTwo_1036()
    begin
        CaptionCell(62753, 1036, '');
        Done(Cap('PNC Enu two'));
    end;

    [Test]
    procedure C_MLTwo_Glob()
    begin
        CaptionCell(62753, 1033, 'glob');
        Done(Cap('PNC Deu two'));
    end;

    [Test]
    procedure C_MLTwo_Curr()
    begin
        CaptionCell(62753, 1033, 'curr');
        Done(Cap('PNC Deu two'));
    end;

    local procedure OnlyCell(ReportId: Integer)
    begin
        Setup(3);
        BindSubscription(FileOnly);
        Plain(ReportId);
    end;

    [Test]
    procedure L_1()
    begin
        CaptionCell(62754, 1033, '');
        Done(Cap('Q'));
    end;

    [Test]
    procedure L_100()
    begin
        CaptionCell(62755, 1033, '');
        Done('C=100#A123456789~89J123456789|F=104#A123456789~23456789.pdf|N=0;');
    end;

    [Test]
    procedure L_249()
    begin
        CaptionCell(62756, 1033, '');
        Done('C=249#A123456789~789Y12345678|F=253#A123456789~12345678.pdf|N=0;');
    end;

    [Test]
    procedure L_250()
    begin
        CaptionCell(62757, 1033, '');
        Done('C=250#A123456789~89Y123456789|F=254#A123456789~23456789.pdf|N=0;');
    end;

    [Test]
    procedure L_251()
    begin
        CaptionCell(62758, 1033, '');
        Done(TooLong(251));
    end;

    [Test]
    procedure L_260()
    begin
        CaptionCell(62759, 1033, '');
        Done(TooLong(260));
    end;

    [Test]
    procedure L_300()
    begin
        CaptionCell(62760, 1033, '');
        Done(TooLong(300));
    end;

    [Test]
    procedure L_300Dot()
    begin
        CaptionCell(62761, 1033, '');
        Done(TooLong(300));
    end;

    [Test]
    procedure L_ML300()
    begin
        CaptionCell(62762, 1033, '');
        Done(TooLong(300));
    end;

    [Test]
    procedure L_MLShortDeu()
    begin
        CaptionCell(62762, 1031, '');
        Done(Cap('PNC kurz'));
    end;

    [Test]
    procedure O_250()
    begin
        OnlyCell(62757);
        Done('only F=254#A123456789~23456789.pdf;');
    end;

    [Test]
    procedure O_251()
    begin
        OnlyCell(62758);
        Done(TooLong(251));
    end;

    [Test]
    procedure O_260()
    begin
        OnlyCell(62759);
        Done(TooLong(260));
    end;

    [Test]
    procedure O_300()
    begin
        OnlyCell(62760);
        Done(TooLong(300));
    end;

    [Test]
    procedure O_300Dot()
    begin
        OnlyCell(62761);
        Done(TooLong(300));
    end;

    [Test]
    procedure O_ML300()
    begin
        OnlyCell(62762);
        Done(TooLong(300));
    end;

    // What the record reference holds beyond filter group 0.
    [Test]
    procedure R_Group2More()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FilterGroup(2);
        Row.SetRange("No.", 2, 3);
        Row.FilterGroup(0);
        Sw.Set('more');
        RunRec(62744, Row);
        Done(Rec('PNC Base', '', '0', '', 'Field1)') +
          'Count=2;G2=No.: 2..3|V2=VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));');
    end;

    [Test]
    procedure R_MarkedMore()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Sw.Set('more');
        RunRec(62744, Row);
        Done('C=PNC Base|F=PNC Base.pdf|N=62744;G=Marked: Yes|1=2|2=b;R=PNC Row: 2|V=VERSION(1) SORTING(Field1);T=No|M=Yes;' +
          'Count=1;G2=Marked: Yes|V2=VERSION(1) SORTING(Field1);');
    end;

    [Test]
    procedure R_DivFilterMore()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.FindFirst();
        Sw.Set('more');
        RunRec(62745, Row);
        Done(Rec('PNC Div Filter', '', '1', 'a', 'Field1)') + 'Count=3;G2=|V2=VERSION(1) SORTING(Field1);');
    end;

    // A caption over 250 characters without any subscriber bound, and on the other routes.
    local procedure Silent(ReportId: Integer; Rows: Integer)
    begin
        Setup(Rows);
        if TryRun(ReportId) then
            Log.Add('ran')
        else
            Log.Add('ERR=' + GetLastErrorText());
    end;

    [Test]
    procedure N_250()
    begin
        Silent(62757, 3);
        Done('ran;');
    end;

    [Test]
    procedure N_251()
    begin
        Silent(62758, 3);
        Done(TooLong(251));
    end;

    [Test]
    procedure N_ML300()
    begin
        Silent(62762, 3);
        Done(TooLong(300));
    end;

    [Test]
    procedure N_251NoRows()
    begin
        Silent(62758, 0);
        Done(TooLong(251));
    end;

    [Test]
    procedure L_251NoRows()
    begin
        Setup(0);
        Listen();
        Plain(62758);
        Done(TooLong(251));
    end;

    [Test]
    procedure X_Modal251()
    begin
        Setup(3);
        asserterror Report.RunModal(62758, false, false);
        Log.Add('ERR=' + GetLastErrorText());
        Done(TooLong(251));
    end;

    [Test]
    procedure X_Exec251()
    begin
        Setup(3);
        asserterror Report.Execute(62758, '');
        Log.Add('ERR=' + GetLastErrorText());
        Done(TooLong(251));
    end;

    // A listener bound during the forward event OnGetFilename.
    local procedure BindCell(ReportId: Integer; Language: Integer; Mode: Text)
    begin
        Setup(3);
        BindSubscription(Binder);
        GlobalLanguage(Language);
        Sw.Set(Mode);
        Plain(ReportId);
    end;

    [Test]
    procedure B_Run()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        BindSubscription(Binder);
        Report.Run(62744, false, false, Row);
        Done('bind;' + Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure B_Modal()
    var
        Row: Record "PNC Row";
    begin
        Setup(3);
        Row.Get(2);
        BindSubscription(Binder);
        Report.RunModal(62744, false, false, Row);
        Done('bind;' + Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure B_Exec()
    var
        Row: Record "PNC Row";
        Ref: RecordRef;
    begin
        Setup(3);
        Row.Get(2);
        Ref.GetTable(Row);
        BindSubscription(Binder);
        Report.Execute(62744, '', Ref);
        Done('bind;' + Rec('PNC Base', '', '2', 'b', 'Field1)'));
    end;

    [Test]
    procedure B_ViewRun()
    var
        Row: Record "PNC Row";
        Rep: Report "PNC Base";
    begin
        Setup(3);
        Row.SetRange("No.", 2, 3);
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        BindSubscription(Binder);
        Rep.Run();
        Done('bind;' + Cap('PNC Base'));
    end;

    [Test]
    procedure B_Len300()
    begin
        BindCell(62760, 1033, '');
        Done(TooLong(300));
    end;

    [Test]
    procedure B_MLTwo_1036()
    begin
        BindCell(62753, 1036, '');
        Done('bind;' + Cap('PNC Enu two'));
    end;

    [Test]
    procedure B_MLTwo_Curr()
    begin
        BindCell(62753, 1033, 'curr');
        Done('bind;' + Cap('PNC Deu two'));
    end;
}
