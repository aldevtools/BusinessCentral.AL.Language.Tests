// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-saveascsv-integer-outstream-integer-string-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-saveasxml-integer-outstream-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/query/query-saveasjson-integer-outstream-method
// Scope: in-scope
// local object: the error names the object that makes the call, so the callers are under test; most run in a trigger, an event or a handler
// Probe (al-runner issue 10765): the static Query.SaveAsXml, SaveAsJson and SaveAsCsv with a number no query has. "LT CG Query Leads"
//   (SaveAs_UnknownQueryId_Errors) has each of them once, in a try function of the test codeunit; the "P105" tests have the used result of
//   SaveAsXml and SaveAsCsv. Here is the area around them: every number of arguments and CSV format, the numbers at the edges, what counts as
//   using the result, and who makes the call.
//   * With the result dropped every form raises the missing-object error, for every number. The format of SaveAsCsv is not looked at.
//   * With the result used every form answers No, raises nothing and writes nothing. It sets the last error: another text, one for
//     numbers below 2000000000 and one from there, the code MetadataNotFound and no call stack.
//   * The error names the object one frame below the code that makes the call; a page or report trigger names its own object,
//     and a TryFunction whose result is used names the codeunit that has it.
//   SaveAsCsv_UnknownQueryId and SaveAsXml_UnknownQueryId ("LT XpT Query Save") do not raise because query 1 exists: it is "Distinct
//   Items Sold" of the Base Application.
//   * An OutStream nothing created changes none of it.
//   * SaveAsJson of a query that exists writes the file of the query variable and answers Yes (the two other methods: "LT SM QryXml Content"
//     and "LT XpT Query Save").
//   Skipped: the overloads with a file name do not compile for the cloud (must-not-compile 0647 to 0649). The direct call from the test
//   method names the test runner's codeunit, so only its code and the end of its text are asserted.
//   Measured on BC 28.5 (Docker, Linux); 27.5 and 29.0 are left to CI.
// BC versions: 27.5+
// Fixtures used: ALT Universal, Probe Observer; own objects 51008 to 51015
interface "QRY MissingId Saver"
{
    procedure Save(Form: Integer; Id: Integer);
}

codeunit 51008 "QRY MissingId Inner" implements "QRY MissingId Saver"
{
    var
        TempBlob: Codeunit "Temp Blob";

    // The result of the call, or 'dropped'.
    procedure SaveForm(Form: Integer; Id: Integer; UseResult: Boolean): Text
    var
        OutS: OutStream;
        Ok: Boolean;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                if UseResult then
                    Ok := Query.SaveAsXml(Id, OutS)
                else
                    Query.SaveAsXml(Id, OutS);
            2:
                if UseResult then
                    Ok := Query.SaveAsJson(Id, OutS)
                else
                    Query.SaveAsJson(Id, OutS);
            3:
                if UseResult then
                    Ok := Query.SaveAsCsv(Id, OutS)
                else
                    Query.SaveAsCsv(Id, OutS);
            4:
                if UseResult then
                    Ok := Query.SaveAsCsv(Id, OutS, 1)
                else
                    Query.SaveAsCsv(Id, OutS, 1);
            5:
                if UseResult then
                    Ok := Query.SaveAsCsv(Id, OutS, 1, '')
                else
                    Query.SaveAsCsv(Id, OutS, 1, '');
            6:
                if UseResult then
                    Ok := Query.SaveAsCsv(Id, OutS, 1, ';')
                else
                    Query.SaveAsCsv(Id, OutS, 1, ';');
            7:
                if UseResult then
                    Ok := Query.SaveAsCsv(Id, OutS, 2, '')
                else
                    Query.SaveAsCsv(Id, OutS, 2, '');
            8:
                if UseResult then
                    Ok := Query.SaveAsCsv(Id, OutS, 0, '')
                else
                    Query.SaveAsCsv(Id, OutS, 0, '');
            9:
                if UseResult then
                    Ok := Query.SaveAsCsv(Id, OutS, 7, 'ab')
                else
                    Query.SaveAsCsv(Id, OutS, 7, 'ab');
        end;
        if UseResult then
            exit(Format(Ok));
        exit('dropped');
    end;

    procedure Save(Form: Integer; Id: Integer)
    begin
        SaveForm(Form, Id, false);
    end;

    procedure SaveHere(Form: Integer; Id: Integer)
    var
        OutS: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                Query.SaveAsXml(Id, OutS);
            2:
                Query.SaveAsJson(Id, OutS);
            3:
                Query.SaveAsCsv(Id, OutS);
        end;
    end;

    [TryFunction]
    procedure TrySaveHere(Form: Integer; Id: Integer)
    var
        OutS: OutStream;
    begin
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                Query.SaveAsXml(Id, OutS);
            2:
                Query.SaveAsJson(Id, OutS);
            3:
                Query.SaveAsCsv(Id, OutS);
        end;
    end;

    procedure AsCondition(Form: Integer; Id: Integer): Text
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                if Query.SaveAsXml(Id, OutS) then
                    exit('true');
            2:
                if Query.SaveAsJson(Id, OutS) then
                    exit('true');
            3:
                if Query.SaveAsCsv(Id, OutS) then
                    exit('true');
        end;
        exit('false');
    end;

    procedure AsArgument(Form: Integer; Id: Integer): Text
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                exit(Format(Query.SaveAsXml(Id, OutS)));
            2:
                exit(Format(Query.SaveAsJson(Id, OutS)));
            3:
                exit(Format(Query.SaveAsCsv(Id, OutS)));
        end;
    end;

    procedure AsReturnValue(Form: Integer; Id: Integer): Boolean
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                exit(Query.SaveAsXml(Id, OutS));
            2:
                exit(Query.SaveAsJson(Id, OutS));
            3:
                exit(Query.SaveAsCsv(Id, OutS));
        end;
    end;

    procedure Length(): Integer
    begin
        exit(TempBlob.Length());
    end;
}

codeunit 51009 "QRY MissingId Outer"
{
    procedure SaveHere(Form: Integer; Id: Integer)
    var
        Inner: Codeunit "QRY MissingId Inner";
    begin
        Inner.SaveHere(Form, Id);
    end;

    [IntegrationEvent(false, false)]
    procedure OnSave(Form: Integer; Id: Integer)
    begin
    end;
}

codeunit 51010 "QRY MissingId Top"
{
    procedure SaveHere(Form: Integer; Id: Integer)
    var
        Outer: Codeunit "QRY MissingId Outer";
    begin
        Outer.SaveHere(Form, Id);
    end;
}

codeunit 51011 "QRY MissingId Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"QRY MissingId Outer", 'OnSave', '', false, false)]
    local procedure SaveOnSave(Form: Integer; Id: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                Query.SaveAsXml(Id, OutS);
            2:
                Query.SaveAsJson(Id, OutS);
            3:
                Query.SaveAsCsv(Id, OutS);
        end;
    end;
}

table 51008 "QRY MissingId Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Form; Integer) { }
        field(2; "Query Id"; Integer) { }
        field(3; "Save Now"; Boolean)
        {
            trigger OnValidate()
            var
                TempBlob: Codeunit "Temp Blob";
                OutS: OutStream;
            begin
                TempBlob.CreateOutStream(OutS);
                case Form of
                    1:
                        Query.SaveAsXml("Query Id", OutS);
                    2:
                        Query.SaveAsJson("Query Id", OutS);
                    3:
                        Query.SaveAsCsv("Query Id", OutS);
                end;
            end;
        }
    }

    keys
    {
        key(PK; Form) { Clustered = true; }
    }

    trigger OnInsert()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                Query.SaveAsXml("Query Id", OutS);
            2:
                Query.SaveAsJson("Query Id", OutS);
            3:
                Query.SaveAsCsv("Query Id", OutS);
        end;
    end;
}

codeunit 51012 "QRY MissingId On Run"
{
    TableNo = "QRY MissingId Row";

    trigger OnRun()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Rec.Form of
            1:
                Query.SaveAsXml(Rec."Query Id", OutS);
            2:
                Query.SaveAsJson(Rec."Query Id", OutS);
            3:
                Query.SaveAsCsv(Rec."Query Id", OutS);
        end;
    end;
}

page 51008 "QRY MissingId Page"
{
    PageType = Card;
    SourceTable = "QRY MissingId Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(FormControl; Rec.Form) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SaveNow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    TempBlob: Codeunit "Temp Blob";
                    OutS: OutStream;
                begin
                    TempBlob.CreateOutStream(OutS);
                    case FormOf of
                        1:
                            Query.SaveAsXml(IdOf, OutS);
                        2:
                            Query.SaveAsJson(IdOf, OutS);
                        3:
                            Query.SaveAsCsv(IdOf, OutS);
                    end;
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case OnOpenForm of
            1:
                Query.SaveAsXml(IdOf, OutS);
            2:
                Query.SaveAsJson(IdOf, OutS);
            3:
                Query.SaveAsCsv(IdOf, OutS);
        end;
    end;

    var
        FormOf: Integer;
        IdOf: Integer;
        OnOpenForm: Integer;

    procedure SetAction(Form: Integer; Id: Integer)
    begin
        FormOf := Form;
        IdOf := Id;
    end;

    procedure SetOpen(Form: Integer; Id: Integer)
    begin
        OnOpenForm := Form;
        IdOf := Id;
    end;
}

report 51008 "QRY MissingId Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case FormOf of
            1:
                Query.SaveAsXml(IdOf, OutS);
            2:
                Query.SaveAsJson(IdOf, OutS);
            3:
                Query.SaveAsCsv(IdOf, OutS);
        end;
    end;

    var
        FormOf: Integer;
        IdOf: Integer;

    procedure SetForm(Form: Integer; Id: Integer)
    begin
        FormOf := Form;
        IdOf := Id;
    end;
}

query 51009 "QRY MissingId Rows"
{
    QueryType = Normal;
    OrderBy = ascending(FormColumn);

    elements
    {
        dataitem(Row; "QRY MissingId Row")
        {
            column(FormColumn; Form) { }
            column(QueryId; "Query Id") { }
            column(SaveNow; "Save Now") { }
        }
    }
}

query 51010 "QRY MissingId Filtered"
{
    QueryType = Normal;
    OrderBy = ascending(FormColumn);

    elements
    {
        dataitem(Row; "QRY MissingId Row")
        {
            column(FormColumn; Form) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        CurrQuery.SetRange(FormColumn, 2);
    end;
}

query 51011 "QRY MissingId Filter Text"
{
    QueryType = Normal;
    OrderBy = ascending(FormColumn);

    elements
    {
        dataitem(Row; "QRY MissingId Row")
        {
            column(FormColumn; Form) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        CurrQuery.SetFilter(FormColumn, '>1');
    end;
}

query 51012 "QRY MissingId Top Rows"
{
    QueryType = Normal;
    OrderBy = ascending(FormColumn);

    elements
    {
        dataitem(Row; "QRY MissingId Row")
        {
            column(FormColumn; Form) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        CurrQuery.TopNumberOfRows(1);
    end;
}

query 51013 "QRY MissingId Raises"
{
    QueryType = Normal;

    elements
    {
        dataitem(Row; "QRY MissingId Row")
        {
            column(FormColumn; Form) { }
        }
    }

    trigger OnBeforeOpen()
    begin
        Error('not this query');
    end;
}

query 51014 "QRY MissingId Fields"
{
    QueryType = Normal;

    elements
    {
        dataitem(Field; Field)
        {
            column(TableNo; TableNo) { }
        }
    }
}

query 51015 "QRY MissingId Types"
{
    QueryType = Normal;
    OrderBy = ascending(EntryNo);

    elements
    {
        dataitem(Universal; "ALT Universal")
        {
            column(EntryNo; "Entry No.") { }
            column(TextValue; "Text Field") { }
            column(CodeValue; "Code Field") { }
            column(DecimalValue; "Decimal Field") { }
            column(DateValue; "Date Field") { }
        }
    }
}

codeunit 51013 "QRY MissingId Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Inner: Codeunit "QRY MissingId Inner";
        HandlerForm: Integer;

    local procedure Initialize()
    var
        Row: Record "QRY MissingId Row";
    begin
        Row.DeleteAll();
        ClearLastError();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(1, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(1, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(1, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(1, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(1, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(1, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(1, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(1, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(1, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(1, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(1, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(1, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(1, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(1, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(2, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(2, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(2, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(2, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(2, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(2, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(2, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(2, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(2, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(2, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(2, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(2, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(2, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(2, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(3, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(3, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(3, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(3, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(3, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(3, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(3, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(3, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(3, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(3, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(3, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(3, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(3, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(3, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat1_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(4, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(4, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(4, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(4, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(4, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(4, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(4, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat1_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(4, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(4, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(4, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(4, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(4, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(4, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(4, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat1Blank_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(5, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(5, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(5, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(5, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(5, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(5, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(5, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat1Blank_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(5, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(5, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(5, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(5, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(5, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(5, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(5, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat1Semicolon_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(6, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(6, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(6, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(6, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(6, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(6, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(6, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat1Semicolon_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(6, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(6, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(6, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(6, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(6, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(6, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(6, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat2Blank_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(7, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(7, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(7, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(7, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(7, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(7, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(7, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat2Blank_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(7, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(7, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(7, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(7, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(7, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(7, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(7, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat0Blank_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(8, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(8, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(8, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(8, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(8, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(8, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(8, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat0Blank_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(8, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(8, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(8, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(8, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(8, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(8, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(8, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat7Text_MissingId_ResultDropped_Raises()
    begin
        Initialize();

        asserterror Inner.Save(9, 0);
        Observer.ObserveError('0');
        Observer.Observe('0 length', Format(Inner.Length()));
        asserterror Inner.Save(9, -1);
        Observer.ObserveError('minus 1');
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        asserterror Inner.Save(9, 51008);
        Observer.ObserveError('a codeunit');
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        asserterror Inner.Save(9, 99999999);
        Observer.ObserveError('no object');
        Observer.Observe('no object length', Format(Inner.Length()));
        asserterror Inner.Save(9, 1999999999);
        Observer.ObserveError('last application number');
        Observer.Observe('last application number length', Format(Inner.Length()));
        asserterror Inner.Save(9, 2000000000);
        Observer.ObserveError('first system number');
        Observer.Observe('first system number length', Format(Inner.Length()));
        asserterror Inner.Save(9, 2147483647);
        Observer.ObserveError('largest');
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Expect('0|text', 'You tried to invoke the Query object with the ID 0 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('0|code', 'AL:MetadataNotFound');
        Observer.Expect('0 length', '0');
        Observer.Expect('minus 1|text', 'You tried to invoke the Query object with the ID -1 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('minus 1|code', 'AL:MetadataNotFound');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('a codeunit|text', 'You tried to invoke the Query object with the ID 51008 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('a codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('no object|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('no object|code', 'AL:MetadataNotFound');
        Observer.Expect('no object length', '0');
        Observer.Expect('last application number|text', 'You tried to invoke the Query object with the ID 1999999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('last application number|code', 'AL:MetadataNotFound');
        Observer.Expect('last application number length', '0');
        Observer.Expect('first system number|text', 'You tried to invoke the Query object with the ID 2000000000 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('first system number|code', 'AL:MetadataNotFound');
        Observer.Expect('first system number length', '0');
        Observer.Expect('largest|text', 'You tried to invoke the Query object with the ID 2147483647 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('largest|code', 'AL:MetadataNotFound');
        Observer.Expect('largest length', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsvFormat7Text_MissingId_ResultUsed_AnswersNo()
    begin
        Initialize();

        Observer.Observe('0', Inner.SaveForm(9, 0, true));
        Observer.Observe('0 length', Format(Inner.Length()));
        Observer.Observe('0 last error', GetLastErrorText());
        Observer.Observe('0 last code', GetLastErrorCode());
        Observer.Observe('0 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('minus 1', Inner.SaveForm(9, -1, true));
        Observer.Observe('minus 1 length', Format(Inner.Length()));
        Observer.Observe('minus 1 last error', GetLastErrorText());
        Observer.Observe('minus 1 last code', GetLastErrorCode());
        Observer.Observe('minus 1 call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('a codeunit', Inner.SaveForm(9, 51008, true));
        Observer.Observe('a codeunit length', Format(Inner.Length()));
        Observer.Observe('a codeunit last error', GetLastErrorText());
        Observer.Observe('a codeunit last code', GetLastErrorCode());
        Observer.Observe('a codeunit call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('no object', Inner.SaveForm(9, 99999999, true));
        Observer.Observe('no object length', Format(Inner.Length()));
        Observer.Observe('no object last error', GetLastErrorText());
        Observer.Observe('no object last code', GetLastErrorCode());
        Observer.Observe('no object call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('last application number', Inner.SaveForm(9, 1999999999, true));
        Observer.Observe('last application number length', Format(Inner.Length()));
        Observer.Observe('last application number last error', GetLastErrorText());
        Observer.Observe('last application number last code', GetLastErrorCode());
        Observer.Observe('last application number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('first system number', Inner.SaveForm(9, 2000000000, true));
        Observer.Observe('first system number length', Format(Inner.Length()));
        Observer.Observe('first system number last error', GetLastErrorText());
        Observer.Observe('first system number last code', GetLastErrorCode());
        Observer.Observe('first system number call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Observe('largest', Inner.SaveForm(9, 2147483647, true));
        Observer.Observe('largest length', Format(Inner.Length()));
        Observer.Observe('largest last error', GetLastErrorText());
        Observer.Observe('largest last code', GetLastErrorCode());
        Observer.Observe('largest call stack', GetLastErrorCallStack());
        ClearLastError();
        Observer.Expect('0', 'No');
        Observer.Expect('0 length', '0');
        Observer.Expect('0 last error', '\      The metadata object Query 0 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 0 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('0 last code', 'MetadataNotFound');
        Observer.Expect('0 call stack', '');
        Observer.Expect('minus 1', 'No');
        Observer.Expect('minus 1 length', '0');
        Observer.Expect('minus 1 last error', '\      The metadata object Query -1 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query -1 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('minus 1 last code', 'MetadataNotFound');
        Observer.Expect('minus 1 call stack', '');
        Observer.Expect('a codeunit', 'No');
        Observer.Expect('a codeunit length', '0');
        Observer.Expect('a codeunit last error', '\      The metadata object Query 51008 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 51008 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('a codeunit last code', 'MetadataNotFound');
        Observer.Expect('a codeunit call stack', '');
        Observer.Expect('no object', 'No');
        Observer.Expect('no object length', '0');
        Observer.Expect('no object last error', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('no object last code', 'MetadataNotFound');
        Observer.Expect('no object call stack', '');
        Observer.Expect('last application number', 'No');
        Observer.Expect('last application number length', '0');
        Observer.Expect('last application number last error', '\      The metadata object Query 1999999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 1999999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('last application number last code', 'MetadataNotFound');
        Observer.Expect('last application number call stack', '');
        Observer.Expect('first system number', 'No');
        Observer.Expect('first system number length', '0');
        Observer.Expect('first system number last error', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number last code', 'MetadataNotFound');
        Observer.Expect('first system number call stack', '');
        Observer.Expect('largest', 'No');
        Observer.Expect('largest length', '0');
        Observer.Expect('largest last error', '\      The system metadata object Query 2147483647 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('largest last code', 'MetadataNotFound');
        Observer.Expect('largest call stack', '');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_EveryUseOfTheResult_AnswersNo()
    begin
        Initialize();

        Observer.Observe('condition', Inner.AsCondition(1, 99999999));
        Observer.Observe('argument', Inner.AsArgument(1, 99999999));
        Observer.Observe('return value', Format(Inner.AsReturnValue(1, 99999999)));
        Observer.Observe('last code', GetLastErrorCode());
        Observer.Expect('condition', 'false');
        Observer.Expect('argument', 'No');
        Observer.Expect('return value', 'No');
        Observer.Expect('last code', 'MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_TestMethod_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        ErrorText: Text;
    begin
        Initialize();

        TempBlob.CreateOutStream(OutS);
        asserterror Query.SaveAsXml(99999999, OutS);
        ErrorText := GetLastErrorText();
        Observer.Observe('start', CopyStr(ErrorText, 1, StrPos(ErrorText, ' from the object')));
        Observer.Observe('end', CopyStr(ErrorText, StrPos(ErrorText, 'An object with that ID')));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('start', 'You tried to invoke the Query object with the ID 99999999 ');
        Observer.Expect('end', 'An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_OwnProcedure_Raises()
    begin
        Initialize();

        asserterror SaveHere(1, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_Helper_Raises()
    begin
        Initialize();

        asserterror Inner.SaveHere(1, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_HelperOfAHelper_Raises()
    var
        Outer: Codeunit "QRY MissingId Outer";
    begin
        Initialize();

        asserterror Outer.SaveHere(1, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_ThirdHelper_Raises()
    var
        Top: Codeunit "QRY MissingId Top";
    begin
        Initialize();

        asserterror Top.SaveHere(1, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_TryFunctionUsed_Raises()
    begin
        Initialize();

        Observer.Observe('ok', Format(Inner.TrySaveHere(1, 99999999)));
        Observer.Expect('ok', 'No');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_TryFunctionStatement_Raises()
    begin
        Initialize();

        asserterror Inner.TrySaveHere(1, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_Interface_Raises()
    var
        Saver: Interface "QRY MissingId Saver";
    begin
        Initialize();

        Saver := Inner;
        asserterror Saver.Save(1, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_Subscriber_Raises()
    var
        Outer: Codeunit "QRY MissingId Outer";
    begin
        Initialize();

        asserterror Outer.OnSave(1, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_TableOnInsert_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 99999999;
        asserterror Row.Insert(true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_FieldOnValidate_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 99999999;
        asserterror Row.Validate("Save Now", true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_CodeunitOnRun_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 99999999;
        asserterror Codeunit.Run(Codeunit::"QRY MissingId On Run", Row);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_CodeunitOnRunGuarded_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 99999999;
        Commit();
        Observer.Observe('ok', Format(Codeunit.Run(Codeunit::"QRY MissingId On Run", Row)));
        Observer.Expect('ok', 'No');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_ReportOnPreReport_Raises()
    var
        SaveReport: Report "QRY MissingId Report";
    begin
        Initialize();

        SaveReport.SetForm(1, 99999999);
        asserterror SaveReport.Run();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Report. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_PageOnOpenPage_Raises()
    var
        SavePage: Page "QRY MissingId Page";
        TestPage: TestPage "QRY MissingId Page";
    begin
        Initialize();

        TestPage.Trap();
        SavePage.SetOpen(1, 99999999);
        asserterror SavePage.Run();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_PageAction_Raises()
    var
        SavePage: Page "QRY MissingId Page";
        TestPage: TestPage "QRY MissingId Page";
    begin
        Initialize();

        TestPage.Trap();
        SavePage.SetAction(1, 99999999);
        SavePage.Run();
        asserterror TestPage.SaveNow.Invoke();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'TestWrapped:AL');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveInMessage')]
    procedure Query_StaticXml_MissingId_MessageHandler_Raises()
    begin
        Initialize();

        HandlerForm := 1;
        asserterror Message('save');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_EveryUseOfTheResult_AnswersNo()
    begin
        Initialize();

        Observer.Observe('condition', Inner.AsCondition(2, 99999999));
        Observer.Observe('argument', Inner.AsArgument(2, 99999999));
        Observer.Observe('return value', Format(Inner.AsReturnValue(2, 99999999)));
        Observer.Observe('last code', GetLastErrorCode());
        Observer.Expect('condition', 'false');
        Observer.Expect('argument', 'No');
        Observer.Expect('return value', 'No');
        Observer.Expect('last code', 'MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_TestMethod_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        ErrorText: Text;
    begin
        Initialize();

        TempBlob.CreateOutStream(OutS);
        asserterror Query.SaveAsJson(99999999, OutS);
        ErrorText := GetLastErrorText();
        Observer.Observe('start', CopyStr(ErrorText, 1, StrPos(ErrorText, ' from the object')));
        Observer.Observe('end', CopyStr(ErrorText, StrPos(ErrorText, 'An object with that ID')));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('start', 'You tried to invoke the Query object with the ID 99999999 ');
        Observer.Expect('end', 'An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_OwnProcedure_Raises()
    begin
        Initialize();

        asserterror SaveHere(2, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_Helper_Raises()
    begin
        Initialize();

        asserterror Inner.SaveHere(2, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_HelperOfAHelper_Raises()
    var
        Outer: Codeunit "QRY MissingId Outer";
    begin
        Initialize();

        asserterror Outer.SaveHere(2, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_ThirdHelper_Raises()
    var
        Top: Codeunit "QRY MissingId Top";
    begin
        Initialize();

        asserterror Top.SaveHere(2, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_TryFunctionUsed_Raises()
    begin
        Initialize();

        Observer.Observe('ok', Format(Inner.TrySaveHere(2, 99999999)));
        Observer.Expect('ok', 'No');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_TryFunctionStatement_Raises()
    begin
        Initialize();

        asserterror Inner.TrySaveHere(2, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_Interface_Raises()
    var
        Saver: Interface "QRY MissingId Saver";
    begin
        Initialize();

        Saver := Inner;
        asserterror Saver.Save(2, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_Subscriber_Raises()
    var
        Outer: Codeunit "QRY MissingId Outer";
    begin
        Initialize();

        asserterror Outer.OnSave(2, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_TableOnInsert_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 2;
        Row."Query Id" := 99999999;
        asserterror Row.Insert(true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_FieldOnValidate_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 2;
        Row."Query Id" := 99999999;
        asserterror Row.Validate("Save Now", true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_CodeunitOnRun_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 2;
        Row."Query Id" := 99999999;
        asserterror Codeunit.Run(Codeunit::"QRY MissingId On Run", Row);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_CodeunitOnRunGuarded_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 2;
        Row."Query Id" := 99999999;
        Commit();
        Observer.Observe('ok', Format(Codeunit.Run(Codeunit::"QRY MissingId On Run", Row)));
        Observer.Expect('ok', 'No');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_ReportOnPreReport_Raises()
    var
        SaveReport: Report "QRY MissingId Report";
    begin
        Initialize();

        SaveReport.SetForm(2, 99999999);
        asserterror SaveReport.Run();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Report. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_PageOnOpenPage_Raises()
    var
        SavePage: Page "QRY MissingId Page";
        TestPage: TestPage "QRY MissingId Page";
    begin
        Initialize();

        TestPage.Trap();
        SavePage.SetOpen(2, 99999999);
        asserterror SavePage.Run();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_PageAction_Raises()
    var
        SavePage: Page "QRY MissingId Page";
        TestPage: TestPage "QRY MissingId Page";
    begin
        Initialize();

        TestPage.Trap();
        SavePage.SetAction(2, 99999999);
        SavePage.Run();
        asserterror TestPage.SaveNow.Invoke();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'TestWrapped:AL');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveInMessage')]
    procedure Query_StaticJson_MissingId_MessageHandler_Raises()
    begin
        Initialize();

        HandlerForm := 2;
        asserterror Message('save');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_EveryUseOfTheResult_AnswersNo()
    begin
        Initialize();

        Observer.Observe('condition', Inner.AsCondition(3, 99999999));
        Observer.Observe('argument', Inner.AsArgument(3, 99999999));
        Observer.Observe('return value', Format(Inner.AsReturnValue(3, 99999999)));
        Observer.Observe('last code', GetLastErrorCode());
        Observer.Expect('condition', 'false');
        Observer.Expect('argument', 'No');
        Observer.Expect('return value', 'No');
        Observer.Expect('last code', 'MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_TestMethod_Raises()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        ErrorText: Text;
    begin
        Initialize();

        TempBlob.CreateOutStream(OutS);
        asserterror Query.SaveAsCsv(99999999, OutS);
        ErrorText := GetLastErrorText();
        Observer.Observe('start', CopyStr(ErrorText, 1, StrPos(ErrorText, ' from the object')));
        Observer.Observe('end', CopyStr(ErrorText, StrPos(ErrorText, 'An object with that ID')));
        Observer.Observe('code', GetLastErrorCode());
        Observer.Expect('start', 'You tried to invoke the Query object with the ID 99999999 ');
        Observer.Expect('end', 'An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_OwnProcedure_Raises()
    begin
        Initialize();

        asserterror SaveHere(3, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_Helper_Raises()
    begin
        Initialize();

        asserterror Inner.SaveHere(3, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_HelperOfAHelper_Raises()
    var
        Outer: Codeunit "QRY MissingId Outer";
    begin
        Initialize();

        asserterror Outer.SaveHere(3, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_ThirdHelper_Raises()
    var
        Top: Codeunit "QRY MissingId Top";
    begin
        Initialize();

        asserterror Top.SaveHere(3, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_TryFunctionUsed_Raises()
    begin
        Initialize();

        Observer.Observe('ok', Format(Inner.TrySaveHere(3, 99999999)));
        Observer.Expect('ok', 'No');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_TryFunctionStatement_Raises()
    begin
        Initialize();

        asserterror Inner.TrySaveHere(3, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_Interface_Raises()
    var
        Saver: Interface "QRY MissingId Saver";
    begin
        Initialize();

        Saver := Inner;
        asserterror Saver.Save(3, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_Subscriber_Raises()
    var
        Outer: Codeunit "QRY MissingId Outer";
    begin
        Initialize();

        asserterror Outer.OnSave(3, 99999999);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_TableOnInsert_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 3;
        Row."Query Id" := 99999999;
        asserterror Row.Insert(true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_FieldOnValidate_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 3;
        Row."Query Id" := 99999999;
        asserterror Row.Validate("Save Now", true);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_CodeunitOnRun_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 3;
        Row."Query Id" := 99999999;
        asserterror Codeunit.Run(Codeunit::"QRY MissingId On Run", Row);
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_CodeunitOnRunGuarded_Raises()
    var
        Row: Record "QRY MissingId Row";
    begin
        Initialize();

        Row.Form := 3;
        Row."Query Id" := 99999999;
        Commit();
        Observer.Observe('ok', Format(Codeunit.Run(Codeunit::"QRY MissingId On Run", Row)));
        Observer.Expect('ok', 'No');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_ReportOnPreReport_Raises()
    var
        SaveReport: Report "QRY MissingId Report";
    begin
        Initialize();

        SaveReport.SetForm(3, 99999999);
        asserterror SaveReport.Run();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Report. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_PageOnOpenPage_Raises()
    var
        SavePage: Page "QRY MissingId Page";
        TestPage: TestPage "QRY MissingId Page";
    begin
        Initialize();

        TestPage.Trap();
        SavePage.SetOpen(3, 99999999);
        asserterror SavePage.Run();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_PageAction_Raises()
    var
        SavePage: Page "QRY MissingId Page";
        TestPage: TestPage "QRY MissingId Page";
    begin
        Initialize();

        TestPage.Trap();
        SavePage.SetAction(3, 99999999);
        SavePage.Run();
        asserterror TestPage.SaveNow.Invoke();
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'TestWrapped:AL');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SaveInMessage')]
    procedure Query_StaticCsv_MissingId_MessageHandler_Raises()
    begin
        Initialize();

        HandlerForm := 3;
        asserterror Message('save');
        Observer.ObserveError('error');
        Observer.Expect('error|text', 'You tried to invoke the Query object with the ID 99999999 from the object QRY MissingId Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_NoOutStream_AsWithOne()
    var
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();

        asserterror Query.SaveAsXml(99999999, OutS);
        Observer.Observe('dropped code', GetLastErrorCode());
        Observer.Observe('dropped start', CopyStr(GetLastErrorText(), 1, 64));
        ClearLastError();
        Ok := Query.SaveAsXml(99999999, OutS);
        Observer.Observe('used', Format(Ok));
        Observer.Observe('used code', GetLastErrorCode());
        Observer.Expect('dropped code', 'AL:MetadataNotFound');
        Observer.Expect('dropped start', 'You tried to invoke the Query object with the ID 99999999 from t');
        Observer.Expect('used', 'No');
        Observer.Expect('used code', 'MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_NoOutStream_AsWithOne()
    var
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();

        asserterror Query.SaveAsJson(99999999, OutS);
        Observer.Observe('dropped code', GetLastErrorCode());
        Observer.Observe('dropped start', CopyStr(GetLastErrorText(), 1, 64));
        ClearLastError();
        Ok := Query.SaveAsJson(99999999, OutS);
        Observer.Observe('used', Format(Ok));
        Observer.Observe('used code', GetLastErrorCode());
        Observer.Expect('dropped code', 'AL:MetadataNotFound');
        Observer.Expect('dropped start', 'You tried to invoke the Query object with the ID 99999999 from t');
        Observer.Expect('used', 'No');
        Observer.Expect('used code', 'MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_NoOutStream_AsWithOne()
    var
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();

        asserterror Query.SaveAsCsv(99999999, OutS);
        Observer.Observe('dropped code', GetLastErrorCode());
        Observer.Observe('dropped start', CopyStr(GetLastErrorText(), 1, 64));
        ClearLastError();
        Ok := Query.SaveAsCsv(99999999, OutS);
        Observer.Observe('used', Format(Ok));
        Observer.Observe('used code', GetLastErrorCode());
        Observer.Expect('dropped code', 'AL:MetadataNotFound');
        Observer.Expect('dropped start', 'You tried to invoke the Query object with the ID 99999999 from t');
        Observer.Expect('used', 'No');
        Observer.Expect('used code', 'MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_Query_ResultUsed_FileOfTheVariable()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        Rows: Query "QRY MissingId Rows";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
        Ok: Boolean;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Ok := Query.SaveAsJson(Query::"QRY MissingId Rows", OutS);
        Observer.Observe('answer', Format(Ok));
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Rows.SaveAsJson(OutS);
        Clear(Content);
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file of the variable', Content);
        Observer.Expect('answer', 'Yes');
        Observer.Expect('file', '[{"FormColumn":1,"QueryId":1200,"SaveNow":false},{"FormColumn":2,"QueryId":-5,"SaveNow":true}]');
        Observer.Expect('file of the variable', '[{"FormColumn":1,"QueryId":1200,"SaveNow":false},{"FormColumn":2,"QueryId":-5,"SaveNow":true}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_Query_ResultDropped_FileOfTheVariable()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        Rows: Query "QRY MissingId Rows";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Query.SaveAsJson(Query::"QRY MissingId Rows", OutS);
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Rows.SaveAsJson(OutS);
        Clear(Content);
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file of the variable', Content);
        Observer.Expect('file', '[{"FormColumn":1,"QueryId":1200,"SaveNow":false},{"FormColumn":2,"QueryId":-5,"SaveNow":true}]');
        Observer.Expect('file of the variable', '[{"FormColumn":1,"QueryId":1200,"SaveNow":false},{"FormColumn":2,"QueryId":-5,"SaveNow":true}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_Query_NoRows_FileOfTheVariable()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        Rows: Query "QRY MissingId Rows";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
        Ok: Boolean;
    begin
        Initialize();

        TempBlob.CreateOutStream(OutS);
        Ok := Query.SaveAsJson(Query::"QRY MissingId Rows", OutS);
        Observer.Observe('answer', Format(Ok));
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Rows.SaveAsJson(OutS);
        Clear(Content);
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file of the variable', Content);
        Observer.Expect('answer', 'Yes');
        Observer.Expect('file', '[]');
        Observer.Expect('file of the variable', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_ResultUsed_TextWithoutCustomerContent()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();

        TempBlob.CreateOutStream(OutS);
        Ok := Query.SaveAsXml(99999999, OutS);
        Observer.Observe('no object', GetLastErrorText(true));
        ClearLastError();
        Ok := Query.SaveAsXml(2000000000, OutS);
        Observer.Observe('first system number', GetLastErrorText(true));
        ClearLastError();
        Observer.Expect('no object', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_ResultUsed_TextWithoutCustomerContent()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();

        TempBlob.CreateOutStream(OutS);
        Ok := Query.SaveAsJson(99999999, OutS);
        Observer.Observe('no object', GetLastErrorText(true));
        ClearLastError();
        Ok := Query.SaveAsJson(2000000000, OutS);
        Observer.Observe('first system number', GetLastErrorText(true));
        ClearLastError();
        Observer.Expect('no object', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_ResultUsed_TextWithoutCustomerContent()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
    begin
        Initialize();

        TempBlob.CreateOutStream(OutS);
        Ok := Query.SaveAsCsv(99999999, OutS);
        Observer.Observe('no object', GetLastErrorText(true));
        ClearLastError();
        Ok := Query.SaveAsCsv(2000000000, OutS);
        Observer.Observe('first system number', GetLastErrorText(true));
        ClearLastError();
        Observer.Expect('no object', '\      The metadata object Query 99999999 was not found.\      The application might be incompatible with the current compiler. Please unpublish the application that contains the application object Query 99999999 and republish it. \      Or, run a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Expect('first system number', '\      The system metadata object Query 2000000000 was not found.\      Your database is older than what the system application compiled with the current compiler supports.\      Please trigger a technical upgrade of the application database with the ''Force'' flag set.\    ');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenSetRange_ResultUsed_File()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsJson(Query::"QRY MissingId Filtered", OutS)));
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Observer.Expect('answer', 'Yes');
        Observer.Expect('file', '[{"FormColumn":2}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenSetRange_ResultDropped_File()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Query.SaveAsJson(Query::"QRY MissingId Filtered", OutS);
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Observer.Expect('file', '[{"FormColumn":2}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenSetFilter_ResultUsed_File()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsJson(Query::"QRY MissingId Filter Text", OutS)));
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Observer.Expect('answer', 'Yes');
        Observer.Expect('file', '[{"FormColumn":2}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenSetFilter_ResultDropped_File()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Query.SaveAsJson(Query::"QRY MissingId Filter Text", OutS);
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Observer.Expect('file', '[{"FormColumn":2}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenTopNumberOfRows_ResultUsed_File()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsJson(Query::"QRY MissingId Top Rows", OutS)));
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Observer.Expect('answer', 'Yes');
        Observer.Expect('file', '[{"FormColumn":1}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenTopNumberOfRows_ResultDropped_File()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Query.SaveAsJson(Query::"QRY MissingId Top Rows", OutS);
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Observer.Observe('file', Content);
        Observer.Expect('file', '[{"FormColumn":1}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenRaises_ResultUsed_AnswersNo()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsJson(Query::"QRY MissingId Raises", OutS)));
        Observer.ObserveError('error');
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Expect('answer', 'No');
        Observer.Expect('error|text', 'not this query');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('length', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_OnBeforeOpenRaises_ResultDropped_Raises()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        asserterror Query.SaveAsJson(Query::"QRY MissingId Raises", OutS);
        Observer.ObserveError('error');
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Expect('error|text', 'not this query');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('length', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_VirtualTable_ResultUsed_AnswersNo()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsJson(Query::"QRY MissingId Fields", OutS)));
        Observer.ObserveError('error');
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Expect('answer', 'No');
        Observer.Expect('error|text', 'A query cannot be based on a virtual table. Please contact your system administrator.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('length', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_VirtualTable_ResultDropped_Raises()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        TempBlob.CreateOutStream(OutS);
        asserterror Query.SaveAsJson(Query::"QRY MissingId Fields", OutS);
        Observer.ObserveError('error');
        Observer.Observe('length', Format(TempBlob.Length()));
        Observer.Expect('error|text', 'A query cannot be based on a virtual table. Please contact your system administrator.');
        Observer.Expect('error|code', 'DB:Ok');
        Observer.Expect('length', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_TextCodeDecimalDateColumns_File()
    var
        Universal: Record "ALT Universal";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Content: Text;
    begin
        Initialize();

        Universal.DeleteAll();
        Universal."Entry No." := 1;
        Universal."Text Field" := 'a "b" <c> & d';
        Universal."Code Field" := 'AB-1';
        Universal."Decimal Field" := 12.5;
        Universal."Date Field" := 20240305D;
        Universal.Insert();
        Clear(Universal);
        Universal."Entry No." := 2;
        Universal.Insert();
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsJson(Query::"QRY MissingId Types", OutS)));
        TempBlob.CreateInStream(InS);
        InS.Read(Content);
        Universal.DeleteAll();
        Observer.Observe('file', Content);
        Observer.Expect('answer', 'Yes');
        Observer.Expect('file', '[{"EntryNo":1,"TextValue":"a \"b\" <c> & d","CodeValue":"AB-1","DecimalValue":12.5,"DateValue":"2024-03-05T00:00:00Z"},{"EntryNo":2,"TextValue":"","CodeValue":"","DecimalValue":0}]');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticXml_MissingId_ResultUsed_OpenQueryOpensAgain()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        Rows: Query "QRY MissingId Rows";
        OutS: OutStream;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        Rows.Open();
        Rows.Read();
        Observer.Observe('first', Format(Rows.FormColumn));
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsXml(99999999, OutS)));
        Observer.Observe('read goes on', Format(Rows.Read()));
        Observer.Observe('second', Format(Rows.FormColumn));
        Rows.Open();
        Rows.Read();
        Observer.Observe('after the second open', Format(Rows.FormColumn));
        Rows.Close();
        Observer.Expect('first', '1');
        Observer.Expect('answer', 'No');
        Observer.Expect('read goes on', 'Yes');
        Observer.Expect('second', '2');
        Observer.Expect('after the second open', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticJson_MissingId_ResultUsed_OpenQueryOpensAgain()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        Rows: Query "QRY MissingId Rows";
        OutS: OutStream;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        Rows.Open();
        Rows.Read();
        Observer.Observe('first', Format(Rows.FormColumn));
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsJson(99999999, OutS)));
        Observer.Observe('read goes on', Format(Rows.Read()));
        Observer.Observe('second', Format(Rows.FormColumn));
        Rows.Open();
        Rows.Read();
        Observer.Observe('after the second open', Format(Rows.FormColumn));
        Rows.Close();
        Observer.Expect('first', '1');
        Observer.Expect('answer', 'No');
        Observer.Expect('read goes on', 'Yes');
        Observer.Expect('second', '2');
        Observer.Expect('after the second open', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Query_StaticCsv_MissingId_ResultUsed_OpenQueryOpensAgain()
    var
        Row: Record "QRY MissingId Row";
        TempBlob: Codeunit "Temp Blob";
        Rows: Query "QRY MissingId Rows";
        OutS: OutStream;
    begin
        Initialize();

        Row.Form := 1;
        Row."Query Id" := 1200;
        Row.Insert();
        Row.Form := 2;
        Row."Query Id" := -5;
        Row."Save Now" := true;
        Row.Insert();
        Rows.Open();
        Rows.Read();
        Observer.Observe('first', Format(Rows.FormColumn));
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('answer', Format(Query.SaveAsCsv(99999999, OutS)));
        Observer.Observe('read goes on', Format(Rows.Read()));
        Observer.Observe('second', Format(Rows.FormColumn));
        Rows.Open();
        Rows.Read();
        Observer.Observe('after the second open', Format(Rows.FormColumn));
        Rows.Close();
        Observer.Expect('first', '1');
        Observer.Expect('answer', 'No');
        Observer.Expect('read goes on', 'Yes');
        Observer.Expect('second', '2');
        Observer.Expect('after the second open', '1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure SaveInMessage(Txt: Text[1024])
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case HandlerForm of
            1:
                Query.SaveAsXml(99999999, OutS);
            2:
                Query.SaveAsJson(99999999, OutS);
            3:
                Query.SaveAsCsv(99999999, OutS);
        end;
    end;

    local procedure SaveHere(Form: Integer; Id: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Form of
            1:
                Query.SaveAsXml(Id, OutS);
            2:
                Query.SaveAsJson(Id, OutS);
            3:
                Query.SaveAsCsv(Id, OutS);
        end;
    end;
}
