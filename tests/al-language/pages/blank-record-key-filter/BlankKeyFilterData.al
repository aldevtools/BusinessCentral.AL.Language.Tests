// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-onnewrecord
// Scope: in-scope
// local object: the tables and the SingleInstance log of the blank-record key filter probe
// Probe: al-runner issue 12826; every literal asserted in this folder was measured on a local BC.
// Existing cases compared (corpus standing rule 4): pages/newrecord-blank-row and pages/newrecord-blank-row-shapes pin how often
//   the landing of a page over an empty view runs; their filters are on fields outside the primary key. These cells pin which
//   values the blank record holds when the filter is on a primary-key field, and what an error raised at that landing does.
// singleinstance-shared-on-purpose: the page triggers and the test share one log; every test resets it before it opens a page
table 93110 "BKF Line"
{
    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Other; Code[10]) { }
        field(5; "Date Filter"; Date) { FieldClass = FlowFilter; }
    }
    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 93111 "BKF One"
{
    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; Other; Code[10]) { }
    }
    keys
    {
        key(PK; "Doc No.") { Clustered = true; }
    }
}

table 93112 "BKF Val"
{
    fields
    {
        field(1; "Doc No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKF Log";
            begin
                Log.Add('val=' + "Doc No.");
            end;
        }
        field(2; "Line No."; Integer)
        {
            TableRelation = "BKF Head"."No.";
            ValidateTableRelation = false;
        }
        field(3; Rel; Code[20]) { TableRelation = "BKF Head"."No."; }
    }
    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 93113 "BKF Rel"
{
    fields
    {
        field(1; "Doc No."; Code[20]) { TableRelation = "BKF Head"."No."; }
        field(2; "Line No."; Integer) { }
    }
    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

table 93114 "BKF Head"
{
    fields
    {
        field(1; "No."; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 93115 "BKF Err Val"
{
    fields
    {
        field(1; "Doc No."; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKF Log";
            begin
                Log.Add('val=' + "Doc No.");
                Error('BOOM val');
            end;
        }
        field(2; Flag; Boolean) { }
    }
    keys
    {
        key(PK; "Doc No.") { Clustered = true; }
    }
}

table 93116 "BKF Two"
{
    fields
    {
        field(1; K1; Code[20])
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKF Log";
            begin
                Log.Add('v1=' + K1 + '/' + Format(K2));
                if Log.Is(1) then
                    Error('BOOM v1');
            end;
        }
        field(2; K2; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "BKF Log";
            begin
                Log.Add('v2=' + K1 + '/' + Format(K2));
                if Log.Is(2) then
                    Error('BOOM v2');
            end;
        }
        field(3; Flag; Boolean) { }
    }
    keys
    {
        key(PK; K1, K2) { Clustered = true; }
    }
}

codeunit 93117 "BKF Log"
{
    SingleInstance = true;

    var
        T: Text;
        Mode: Integer;

    procedure Reset(NewMode: Integer)
    begin
        T := '';
        Mode := NewMode;
    end;

    procedure Is(AskedMode: Integer): Boolean
    begin
        exit(Mode = AskedMode);
    end;

    procedure Add(S: Text)
    begin
        T += S + '; ';
    end;

    procedure Note(Where: Text; var L: Record "BKF Line")
    begin
        Add(StrSubstNo('%1=%2/%3/%4/%5', Where, L."Doc No.", L."Line No.", L.Flag, L.Other));
    end;

    procedure Last(Where: Text)
    begin
        Add(Where + '[' + GetLastErrorText() + '|' + GetLastErrorCode() + ']');
    end;

    procedure Get(): Text
    begin
        exit(T);
    end;
}
