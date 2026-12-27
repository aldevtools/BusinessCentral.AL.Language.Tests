// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// @expect AL0133 | Argument 1: cannot convert from 'Char' to 'Text'
// A [HandlerFunctions] argument of one character is a Char literal, not a Text: the compiler rejects it,
// also when a handler of that name exists (M below), for a space, a comma, a quote, a non-ASCII
// letter, a verbatim literal and on a procedure without [Test]. Literals of another length are Text.
codeunit 50000 "MNC Test"
{
    Subtype = Test;

    [Test]
    [HandlerFunctions('M')]
    procedure OneLetter()
    begin
    end;

    [Test]
    [HandlerFunctions(' ')]
    procedure Space()
    begin
    end;

    [Test]
    [HandlerFunctions(',')]
    procedure Comma()
    begin
    end;

    [Test]
    [HandlerFunctions('é')]
    procedure NonAscii()
    begin
    end;

    [Test]
    [HandlerFunctions(@'M')]
    procedure Verbatim()
    begin
    end;

    [Test]
    [HandlerFunctions('''')]
    procedure QuoteCharacter()
    begin
    end;

    [HandlerFunctions('M')]
    procedure NotATest()
    begin
    end;

    [MessageHandler]
    procedure M(Message: Text[1024])
    begin
    end;
}
