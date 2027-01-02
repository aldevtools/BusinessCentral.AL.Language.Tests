// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/xmlport/devenv-oninitxmlport-xmlport-trigger
// Scope: in-scope
// Fixtures used: Probe Observer, System Application codeunit "Temp Blob"; Objects only; the tests are in XpInitFirstUseTests.al, the other objects in XpInitFirstUseObjects.al
// Probe: OnInitXmlPort of an XmlPort variable at more kinds of first use (al-runner issue 11596): a TryFunction of the port, a returned
//   variable as argument, an Import of an export-only port, a static Export with a record, a static Import after an uncommitted write,
//   and the TextEncoding of an export set by the trigger and by the caller.
//   "log" holds the triggers and procedures in the order they ran; [..] is a marker of the test.
// BC versions: 27, 28, 29

xmlport 60004 "XPI Try Port"
{
    Direction = Both;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
        if What = ' error' then
            Error('init failed');
    end;

    var
        Log: Codeunit "XPI Log";

    [TryFunction]
    procedure TryPlain()
    begin
        Log.Add('plain');
    end;

    [TryFunction]
    procedure TryArg(NewVal: Text)
    begin
        Log.Add('arg ' + NewVal);
    end;

    [TryFunction]
    procedure TryFail()
    begin
        Log.Add('fail');
        Error('procedure failed');
    end;
}

xmlport 60005 "XPI Export Only Port"
{
    Direction = Export;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
        case What of
            ' quit':
                currXMLport.Quit();
            ' error':
                Error('init failed');
        end;
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "XPI Log";
}

xmlport 60006 "XPI Import Only Port"
{
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }

    trigger OnInitXmlPort()
    var
        What: Text;
    begin
        What := Log.NextAction();
        Log.Add('init' + What);
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre');
    end;

    var
        Log: Codeunit "XPI Log";
}

xmlport 60007 "XPI Export Only Plain"
{
    Direction = Export;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }
}

xmlport 60008 "XPI Import Only Plain"
{
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(V) { }
        }
    }
}
