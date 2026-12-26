// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope
// BC versions: 27, 28, 29 (values read on 28.5; 27.5 and 29.0 by corpus CI)
// local object: the cells need their own Blob fields, pages and procedures; no shared fixture has them.
// Probe: what each route of a record variable keeps: Id, the Text field and the Blob content of the variables involved.

table 97601 "LT Y49 Blob Route Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Txt; Text[30]) { }
        field(3; Bin; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 97628 "LT Y49 Blob Route Lib"
{
    // Id/Txt/content (? when HasValue is true and nothing can be read).
    procedure Show(var R: Record "LT Y49 Blob Route Row"): Text
    var
        S: InStream;
        T: Text;
    begin
        if R.Bin.HasValue() then begin
            R.Bin.CreateInStream(S);
            S.ReadText(T);
        end else
            T := '-';
        exit(Format(R.Id) + '/' + R.Txt + '/' + T);
    end;

    procedure Put(var R: Record "LT Y49 Blob Route Row"; T: Text)
    var
        S: OutStream;
    begin
        R.Txt := CopyStr(T, 1, 30);
        Clear(R.Bin);
        R.Bin.CreateOutStream(S);
        S.WriteText(T);
    end;

    // w: written, not saved; l: read and loaded from its row.
    procedure Make(var R: Record "LT Y49 Blob Route Row"; St: Text)
    var
        Old: Record "LT Y49 Blob Route Row";
    begin
        Old.DeleteAll();
        R.Id := 1;
        Put(R, 'own');
        if St = 'l' then begin
            R.Insert();
            R.Get(1);
            R.CalcFields(Bin);
        end;
    end;
}

page 97604 "LT Y49 Blob Route Card"
{
    SourceTable = "LT Y49 Blob Route Row";
    PageType = Card;
    layout { area(Content) { field(Id; Rec.Id) { } } }
    procedure Put(T: Text)
    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
    begin
        Lib.Put(Rec, T);
    end;
    procedure Show(): Text
    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
    begin
        exit(Lib.Show(Rec));
    end;
}

page 97605 "LT Y49 Blob Route Temp Card"
{
    SourceTable = "LT Y49 Blob Route Row";
    SourceTableTemporary = true;
    PageType = Card;
    layout { area(Content) { field(Id; Rec.Id) { } } }
    procedure Put(T: Text)
    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
    begin
        Lib.Put(Rec, T);
    end;
}

page 97606 "LT Y49 Blob Route Part"
{
    SourceTable = "LT Y49 Blob Route Row";
    PageType = ListPart;
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { } } } }
    procedure Put(T: Text)
    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
    begin
        Lib.Put(Rec, T);
    end;
    procedure Show(): Text
    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
    begin
        exit(Lib.Show(Rec) + '/' + Format(Rec.IsTemporary()));
    end;
    procedure Save(): Text
    begin
        exit(Format(Rec.Modify()));
    end;
}

page 97607 "LT Y49 Blob Route Host"
{
    SourceTable = "LT Y49 Blob Route Row";
    PageType = Card;
    layout { area(Content) { field(Id; Rec.Id) { } part(Sub; "LT Y49 Blob Route Part") { } } }
    procedure Part(How: Text; var S: Record "LT Y49 Blob Route Row"): Text
    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
        Got: Text;
    begin
        CurrPage.Sub.Page.SetRecord(S);
        Got := CurrPage.Sub.Page.Show();
        case How of
            'giver':
                Lib.Put(S, 'giver');
            'part':
                CurrPage.Sub.Page.Put('part');
            'save':
                exit(Got + ' ' + CurrPage.Sub.Page.Save());
            'again':
                begin
                    Lib.Put(S, 'giver');
                    CurrPage.Sub.Page.SetRecord(S);
                end;
        end;
        exit(Got + ' ' + CurrPage.Sub.Page.Show() + ' ' + Lib.Show(S));
    end;
}

codeunit 97629 "LT Y49 Blob Route Events"
{
    [IntegrationEvent(false, false)]
    procedure OnRec(var Given: Record "LT Y49 Blob Route Row"; Got: Record "LT Y49 Blob Route Row"; How: Text; var Step: Integer; var Res: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnTemp(var Given: Record "LT Y49 Blob Route Row"; Got: Record "LT Y49 Blob Route Row" temporary; How: Text; var Step: Integer; var Res: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVar(var Given: Record "LT Y49 Blob Route Row"; Got: Variant; How: Text; var Step: Integer; var Res: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnRef(var Given: Record "LT Y49 Blob Route Row"; Got: RecordRef; How: Text; var Step: Integer; var Res: Text)
    begin
    end;
}

codeunit 97644 "LT Y49 Blob Route Subscribers"
{
    var
        Lib: Codeunit "LT Y49 Blob Route Lib";

    // The first call writes, both show what their parameter holds.
    local procedure Take(var Given: Record "LT Y49 Blob Route Row"; var Got: Record "LT Y49 Blob Route Row"; How: Text; var Step: Integer; var Res: Text)
    begin
        Step += 1;
        if Step = 1 then
            case How of
                'given':
                    Lib.Put(Given, 'first');
                'got':
                    Lib.Put(Got, 'first');
            end;
        Res += Lib.Show(Got) + ' ';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnRec', '', false, false)]
    local procedure RecA(var Given: Record "LT Y49 Blob Route Row"; Got: Record "LT Y49 Blob Route Row"; How: Text; var Step: Integer; var Res: Text)
    begin
        Take(Given, Got, How, Step, Res);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnRec', '', false, false)]
    local procedure RecB(var Given: Record "LT Y49 Blob Route Row"; Got: Record "LT Y49 Blob Route Row"; How: Text; var Step: Integer; var Res: Text)
    begin
        Take(Given, Got, How, Step, Res);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnTemp', '', false, false)]
    local procedure TempA(var Given: Record "LT Y49 Blob Route Row"; Got: Record "LT Y49 Blob Route Row" temporary; How: Text; var Step: Integer; var Res: Text)
    begin
        Take(Given, Got, How, Step, Res);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnTemp', '', false, false)]
    local procedure TempB(var Given: Record "LT Y49 Blob Route Row"; Got: Record "LT Y49 Blob Route Row" temporary; How: Text; var Step: Integer; var Res: Text)
    begin
        Take(Given, Got, How, Step, Res);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnVar', '', false, false)]
    local procedure VarA(var Given: Record "LT Y49 Blob Route Row"; Got: Variant; How: Text; var Step: Integer; var Res: Text)
    var
        R: Record "LT Y49 Blob Route Row";
    begin
        R := Got;
        Take(Given, R, How, Step, Res);
        Got := R;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnVar', '', false, false)]
    local procedure VarB(var Given: Record "LT Y49 Blob Route Row"; Got: Variant; How: Text; var Step: Integer; var Res: Text)
    var
        R: Record "LT Y49 Blob Route Row";
    begin
        R := Got;
        Take(Given, R, How, Step, Res);
        Got := R;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnRef', '', false, false)]
    local procedure RefA(var Given: Record "LT Y49 Blob Route Row"; Got: RecordRef; How: Text; var Step: Integer; var Res: Text)
    var
        R: Record "LT Y49 Blob Route Row";
    begin
        Got.SetTable(R);
        Take(Given, R, How, Step, Res);
        Got.GetTable(R);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT Y49 Blob Route Events", 'OnRef', '', false, false)]
    local procedure RefB(var Given: Record "LT Y49 Blob Route Row"; Got: RecordRef; How: Text; var Step: Integer; var Res: Text)
    var
        R: Record "LT Y49 Blob Route Row";
    begin
        Got.SetTable(R);
        Take(Given, R, How, Step, Res);
        Got.GetTable(R);
    end;

}

codeunit 97645 "LT Y49 Blob Routes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
        Events: Codeunit "LT Y49 Blob Route Events";
        HGiven: Record "LT Y49 Blob Route Row";
        HOther: Record "LT Y49 Blob Route Row";
        HHow: Text;
        HGot: Text;
        HAnswer: Action;

    local procedure Is(Got: Text; Want: Text)
    begin
        if Got <> Want then
            Error('got %1', Got);
    end;

    [ModalPageHandler]
    procedure CardModal(var P: Page "LT Y49 Blob Route Card"; var Answer: Action)
    begin
        Handle(P);
        Answer := HAnswer;
    end;

    [PageHandler]
    procedure CardRun(var P: Page "LT Y49 Blob Route Card")
    begin
        Handle(P);
    end;

    local procedure Handle(var P: Page "LT Y49 Blob Route Card")
    begin
        case HHow of
            'page':
                P.Put('page');
            'set':
                begin
                    HOther.Id := 7;
                    Lib.Put(HOther, 'other');
                    P.SetRecord(HOther);
                end;
        end;
    end;

    [ModalPageHandler]
    procedure TempCardModal(var P: Page "LT Y49 Blob Route Temp Card"; var Answer: Action)
    begin
        P.Put('page');
        Answer := HAnswer;
    end;

    [PageHandler]
    procedure HostRun(var P: Page "LT Y49 Blob Route Host")
    begin
        HGot := P.Part(HHow, HGiven);
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_OK_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::OK;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_LookupOK_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_Cancel_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::Cancel;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_LookupCancel_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::LookupCancel;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_Yes_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::Yes;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_No_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::No;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_set_OK_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'set';
        HAnswer := Action::OK;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '7/other/other');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_set_Cancel_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'set';
        HAnswer := Action::Cancel;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_set_Yes_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'set';
        HAnswer := Action::Yes;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '7/other/other');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalStatement_page_OK_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::OK;
        Page.RunModal(Page::"LT Y49 Blob Route Card", S);
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('TempCardModal')]
    procedure ModalTemp_page_OK_w()
    var
        S: Record "LT Y49 Blob Route Row" temporary;
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::OK;
        if Page.RunModal(Page::"LT Y49 Blob Route Temp Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalVariable_page_OK_w()
    var
        S: Record "LT Y49 Blob Route Row";
        P: Page "LT Y49 Blob Route Card";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::OK;
        P.SetRecord(S);
        if P.RunModal() = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalStatement_page_LookupOK_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        Page.RunModal(Page::"LT Y49 Blob Route Card", S);
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('TempCardModal')]
    procedure ModalTemp_page_LookupOK_w()
    var
        S: Record "LT Y49 Blob Route Row" temporary;
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        if Page.RunModal(Page::"LT Y49 Blob Route Temp Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalVariable_page_LookupOK_w()
    var
        S: Record "LT Y49 Blob Route Row";
        P: Page "LT Y49 Blob Route Card";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        P.SetRecord(S);
        if P.RunModal() = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure Run_page_w()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'w');
        HHow := 'page';
        Page.Run(Page::"LT Y49 Blob Route Card", S);
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_giver_w()
    var
    begin
        Lib.Make(HGiven, 'w');
        HHow := 'giver';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No 1/own/own/No 1/giver/giver');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_part_w()
    var
    begin
        Lib.Make(HGiven, 'w');
        HHow := 'part';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No 1/part/part/No 1/own/own');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_save_w()
    var
    begin
        Lib.Make(HGiven, 'w');
        HHow := 'save';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No No');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_again_w()
    var
    begin
        Lib.Make(HGiven, 'w');
        HHow := 'again';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No 1/giver/giver/No 1/giver/giver');
    end;

    [Test]
    procedure EventRec_given_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'w');
        Events.OnRec(S, S, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/first/first 1/first/first');
    end;

    [Test]
    procedure EventRec_got_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'w');
        Events.OnRec(S, S, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/own/own 1/own/own');
    end;

    [Test]
    procedure EventTemp_given_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'w');
        Events.OnTemp(S, S, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/first/first 1/first/first');
    end;

    [Test]
    procedure EventVar_given_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'w');
        Events.OnVar(S, S, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/own/own 1/first/first');
    end;

    [Test]
    procedure EventVar_got_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'w');
        Events.OnVar(S, S, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/own/own 1/own/own');
    end;

    [Test]
    procedure EventRef_given_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
        RR: RecordRef;
    begin
        Lib.Make(S, 'w');
        RR.GetTable(S);
        Events.OnRef(S, RR, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/own/own 1/first/first');
    end;

    [Test]
    procedure EventRef_got_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
        RR: RecordRef;
    begin
        Lib.Make(S, 'w');
        RR.GetTable(S);
        Events.OnRef(S, RR, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/first/first 1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_OK_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::OK;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_LookupOK_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_Cancel_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::Cancel;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_LookupCancel_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::LookupCancel;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_Yes_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::Yes;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_page_No_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::No;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_set_OK_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'set';
        HAnswer := Action::OK;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '7/other/other');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_set_Cancel_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'set';
        HAnswer := Action::Cancel;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure Modal_set_Yes_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'set';
        HAnswer := Action::Yes;
        if Page.RunModal(Page::"LT Y49 Blob Route Card", S) = Action::None then;
        Is(Lib.Show(S), '7/other/other');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalStatement_page_OK_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::OK;
        Page.RunModal(Page::"LT Y49 Blob Route Card", S);
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('TempCardModal')]
    procedure ModalTemp_page_OK_l()
    var
        S: Record "LT Y49 Blob Route Row" temporary;
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::OK;
        if Page.RunModal(Page::"LT Y49 Blob Route Temp Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalVariable_page_OK_l()
    var
        S: Record "LT Y49 Blob Route Row";
        P: Page "LT Y49 Blob Route Card";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::OK;
        P.SetRecord(S);
        if P.RunModal() = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalStatement_page_LookupOK_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        Page.RunModal(Page::"LT Y49 Blob Route Card", S);
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('TempCardModal')]
    procedure ModalTemp_page_LookupOK_l()
    var
        S: Record "LT Y49 Blob Route Row" temporary;
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        if Page.RunModal(Page::"LT Y49 Blob Route Temp Card", S) = Action::None then;
        Is(Lib.Show(S), '1/page/page');
    end;

    [Test]
    [HandlerFunctions('CardModal')]
    procedure ModalVariable_page_LookupOK_l()
    var
        S: Record "LT Y49 Blob Route Row";
        P: Page "LT Y49 Blob Route Card";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        HAnswer := Action::LookupOK;
        P.SetRecord(S);
        if P.RunModal() = Action::None then;
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('CardRun')]
    procedure Run_page_l()
    var
        S: Record "LT Y49 Blob Route Row";
    begin
        Lib.Make(S, 'l');
        HHow := 'page';
        Page.Run(Page::"LT Y49 Blob Route Card", S);
        Is(Lib.Show(S), '1/own/own');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_giver_l()
    var
    begin
        Lib.Make(HGiven, 'l');
        HHow := 'giver';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No 1/own/own/No 1/giver/giver');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_part_l()
    var
    begin
        Lib.Make(HGiven, 'l');
        HHow := 'part';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No 1/part/part/No 1/own/own');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_save_l()
    var
    begin
        Lib.Make(HGiven, 'l');
        HHow := 'save';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No Yes');
    end;

    [Test]
    [HandlerFunctions('HostRun')]
    procedure Part_again_l()
    var
    begin
        Lib.Make(HGiven, 'l');
        HHow := 'again';
        Page.Run(Page::"LT Y49 Blob Route Host");
        Is(HGot, '1/own/own/No 1/giver/giver/No 1/giver/giver');
    end;

    [Test]
    procedure EventRec_given_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'l');
        Events.OnRec(S, S, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/first/first 1/first/first');
    end;

    [Test]
    procedure EventRec_got_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'l');
        Events.OnRec(S, S, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/own/own 1/own/own');
    end;

    [Test]
    procedure EventTemp_given_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'l');
        Events.OnTemp(S, S, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/first/first 1/first/first');
    end;

    [Test]
    procedure EventVar_given_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'l');
        Events.OnVar(S, S, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/own/own 1/first/first');
    end;

    [Test]
    procedure EventVar_got_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'l');
        Events.OnVar(S, S, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/own/own 1/own/own');
    end;

    [Test]
    procedure EventRef_given_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
        RR: RecordRef;
    begin
        Lib.Make(S, 'l');
        RR.GetTable(S);
        Events.OnRef(S, RR, 'given', Step, Res);
        Is(Res + Lib.Show(S), '1/own/own 1/own/own 1/first/first');
    end;

    [Test]
    procedure EventRef_got_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
        RR: RecordRef;
    begin
        Lib.Make(S, 'l');
        RR.GetTable(S);
        Events.OnRef(S, RR, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/first/first 1/own/own');
    end;
}

// Apart from the others: main refuses these two, which would flag every later test of the same codeunit on main.

codeunit 97646 "LT Y49 Blob Route Temp Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "LT Y49 Blob Route Lib";
        Events: Codeunit "LT Y49 Blob Route Events";

    local procedure Is(Got: Text; Want: Text)
    begin
        if Got <> Want then
            Error('got %1', Got);
    end;

    [Test]
    procedure EventTemp_got_w()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'w');
        Events.OnTemp(S, S, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/own/own 1/own/own');
    end;

    [Test]
    procedure EventTemp_got_l()
    var
        S: Record "LT Y49 Blob Route Row";
        Step: Integer;
        Res: Text;
    begin
        Lib.Make(S, 'l');
        Events.OnTemp(S, S, 'got', Step, Res);
        Is(Res + Lib.Show(S), '1/first/first 1/own/own 1/own/own');
    end;
}
