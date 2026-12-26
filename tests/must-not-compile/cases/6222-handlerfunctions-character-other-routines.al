// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0187 | Attribute 'HandlerFunctions' is valid only for normal methods.
// @expect AL0187 | Attribute 'HandlerFunctions' is valid only for normal methods.
// @expect AL0187 | Attribute 'HandlerFunctions' is valid only for normal methods.
// @expect AL0187 | Attribute 'HandlerFunctions' is valid only for normal methods.
// @expect AL0187 | Attribute 'HandlerFunctions' is valid only for normal methods.
// @expect AL0238 | No overload for attribute 'HandlerFunctions' expects 2 arguments
// @expect AL0238 | No overload for attribute 'HandlerFunctions' expects 2 arguments
// @expect AL0239 | Attribute HandlerFunctions is specified multiple times
// @expect AL0243 | Attribute HandlerFunctions can only be used within a codeunit of subtype Test.
// @expect AL0243 | Attribute HandlerFunctions can only be used within a codeunit of subtype Test.
// @expect AL0243 | Attribute HandlerFunctions can only be used within a codeunit of subtype Test.
// @expect AL0243 | Attribute HandlerFunctions can only be used within a codeunit of subtype Test.
// @expect AL0245 | The signature of procedure 'LocalTest' does not match the signature required by attribute 'Test': procedure cannot be local.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0313 | Attribute HandlerFunctions can only be used within Codeunit.
// @expect AL0501 | Eventsubscribers in test codeunits must use manual binding. Set the property EventSubscriberInstance to Manual.
// A one-character [HandlerFunctions] argument is AL0133 also where the attribute is refused: on object and request page triggers,
// twice on one method, on a local [Test] method, on an event subscriber, outside test codeunits and
// outside codeunits. With two arguments only the first one is converted: ('M', 'Mm') gives AL0133,
// ('Mm', 'M') gives none.
codeunit 50000 "MNC Test"
{
    Subtype = Test;

    [HandlerFunctions('M')]
    trigger OnRun()
    begin
    end;

    [Test]
    [HandlerFunctions('M')]
    local procedure LocalTest()
    begin
    end;

    [Test]
    [HandlerFunctions('M')]
    [HandlerFunctions('M')]
    procedure TwoAttributes()
    begin
    end;

    [Test]
    [HandlerFunctions('M', 'Mm')]
    procedure TwoArguments()
    begin
    end;

    [Test]
    [HandlerFunctions('Mm', 'M')]
    procedure TwoArgumentsSecondOneCharacter()
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"MNC Publisher", 'OnE', '', false, false)]
    [HandlerFunctions('M')]
    local procedure Subscriber()
    begin
    end;

    [MessageHandler]
    procedure M(Message: Text[1024])
    begin
    end;

    [MessageHandler]
    procedure Mm(Message: Text[1024])
    begin
    end;
}

codeunit 50001 "MNC Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnE()
    begin
    end;
}

codeunit 50002 "MNC Plain"
{
    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

codeunit 50003 "MNC Install"
{
    Subtype = Install;

    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

table 50000 "MNC Table"
{
    fields
    {
        field(1; K; Integer) { }
    }

    [HandlerFunctions('M')]
    procedure P()
    begin
    end;

    [HandlerFunctions('M')]
    trigger OnInsert()
    begin
    end;
}

tableextension 50000 "MNC Table Ext" extends "MNC Table"
{
    [HandlerFunctions('M')]
    procedure Q()
    begin
    end;
}

page 50000 "MNC Page"
{
    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

pageextension 50000 "MNC Page Ext" extends "MNC Page"
{
    [HandlerFunctions('M')]
    procedure Q()
    begin
    end;
}

report 50000 "MNC Report"
{
    ProcessingOnly = true;

    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

query 50000 "MNC Query"
{
    elements
    {
        dataitem(D; "MNC Table")
        {
            column(K; K) { }
        }
    }

    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

xmlport 50000 "MNC Port"
{
    schema
    {
        textelement(root) { }
    }

    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

interface "MNC Interface"
{
    [HandlerFunctions('M')]
    procedure P();
}

controladdin "MNC Add-in"
{
    [HandlerFunctions('M')]
    procedure P();
}

codeunit 50004 "MNC Upgrade"
{
    Subtype = Upgrade;

    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

codeunit 50005 "MNC Runner"
{
    Subtype = TestRunner;

    [HandlerFunctions('M')]
    procedure P()
    begin
    end;
}

reportextension 50000 "MNC Report Ext" extends "MNC Report"
{
    [HandlerFunctions('M')]
    procedure Q()
    begin
    end;
}

report 50001 "MNC Request Report"
{
    requestpage
    {
        [HandlerFunctions('M')]
        trigger OnOpenPage()
        begin
        end;
    }
}
