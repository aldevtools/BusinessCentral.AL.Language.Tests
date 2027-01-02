// Fixtures for TestRecordTruncateRefusals.al. One table per refusal reason, so that each test reaches
// exactly the reasons its table name says.
table 72340 "LT TRF Before"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}

table 72341 "LT TRF After"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}

table 72342 "LT TRF Static"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}

table 72343 "LT TRF MediaSet"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pics; MediaSet) { }
    }
    keys { key(PK; Id) { } }
}

table 72344 "LT TRF Media"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
    }
    keys { key(PK; Id) { } }
}

table 72345 "LT TRF Flow"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TRF Before");
        }
    }
    keys { key(PK; Id) { } }
}

table 72346 "LT TRF MediaSub"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
    }
    keys { key(PK; Id) { } }
}

table 72347 "LT TRF FlowSub"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TRF Before");
        }
    }
    keys { key(PK; Id) { } }
}

table 72348 "LT TRF MediaFlow"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TRF Before");
        }
    }
    keys { key(PK; Id) { } }
}

table 72349 "LT TRF Plain"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { } }
}

table 72350 "LT TRF MediaStatic"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
    }
    keys { key(PK; Id) { } }
}

table 72351 "LT TRF SetStatic"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pics; MediaSet) { }
    }
    keys { key(PK; Id) { } }
}

table 72353 "LT TRF FlowManual"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TRF Before");
        }
    }
    keys { key(PK; Id) { } }
}

table 72354 "LT TRF MFStatic"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Pic; Media) { }
        field(3; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT TRF Before");
        }
    }
    keys { key(PK; Id) { } }
}

codeunit 72192 "LT TRF Sub Before"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF Before", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteRow(var Rec: Record "LT TRF Before")
    begin
    end;
}

codeunit 72193 "LT TRF Sub After"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF After", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteRow(var Rec: Record "LT TRF After")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF MediaSub", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteMediaRow(var Rec: Record "LT TRF MediaSub")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF FlowManual", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteFlowManualRow(var Rec: Record "LT TRF FlowManual")
    begin
    end;
}

codeunit 72194 "LT TRF Sub Static"
{
    [EventSubscriber(ObjectType::Table, Database::"LT TRF Static", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteRow(var Rec: Record "LT TRF Static")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF FlowSub", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteFlowRow(var Rec: Record "LT TRF FlowSub")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF MediaStatic", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteMediaStaticRow(var Rec: Record "LT TRF MediaStatic")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF SetStatic", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteSetStaticRow(var Rec: Record "LT TRF SetStatic")
    begin
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT TRF MFStatic", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteMediaFlowRow(var Rec: Record "LT TRF MFStatic")
    begin
    end;
}

codeunit 72195 "LT TRF Noop"
{
    trigger OnRun()
    begin
    end;
}
