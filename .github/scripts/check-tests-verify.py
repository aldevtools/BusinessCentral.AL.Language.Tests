#!/usr/bin/env python3
"""Fail the build when a test records expectations and never verifies them.

Why this exists
---------------
An "observer" codeunit (``Probe Observer`` and its copies) collects what a test
saw (``Observe``) and what it should see (``Expect``). Only ``Verify`` compares
the two and raises. A test that calls ``Expect`` and never reaches ``Verify`` is
green on real BC whatever BC does, so it measures nothing (corpus PR 2478 had
184 of them).

The rule
--------
Every ``[Test]`` procedure that reaches an ``Expect`` of an observer, directly or
through procedures it calls (in the same object or another one), must reach that
observer's ``Verify`` afterwards on every path on which it reached the
``Expect``. ``Discard`` also clears the expectations and counts as the end.

An observer is any object with a procedure ``Expect`` that raises nothing and a
procedure ``Verify`` that can raise. The name of the object does not matter.

A ``Subtype = Test`` codeunit without any ``[Test]`` or ``[TestDataSource]``
procedure is an error too: a test runner that runs the codeunit gets no result
for it and reports that as a failure. ``NO_TEST_ON_PURPOSE`` lists the fixtures
that have to be test codeunits; ci.yml leaves their ids out of the run.

A second kind of finding is only a warning: a test that records no expectation
and reaches no assertion at all.

How it reads AL
---------------
The corpus is about 150 MB of AL, so there is no full parser. Comments and
strings are removed, procedures are cut out by their headers, and each body is
reduced to the words that can matter: control keywords and names of procedures
that exist in the tree. A statement parser (if, case, loops, exit, Error) reads
what is left, in one worker process per CPU. Calls are resolved through the
declared type of the variable. Handler functions of a test
are taken to run before its body. Table and page triggers and event subscribers
are not followed. Preprocessor branches are read twice, once taking the first
branch of every ``#if`` and once the last one, and the findings are joined.
"""
import gc
import multiprocessing
import os
import re
import sys
from collections import defaultdict, deque
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

NAME = r'(?:"[^"\n]*"|[^\W\d]\w*)'
# Comments and strings, except the one string the check reads (HandlerFunctions).
NOISE = re.compile(r"""(handlerfunctions\s*\(\s*'[^'\n]*')|//[^\n]*|'(?:[^'\n]|'')*'|/\*.*?\*/|("[^"\n]*")""",
                   re.S | re.I)
OBJECT = re.compile(
    r'^[ \t]*(codeunit|page|table|report|xmlport|query|interface|enum|tableextension|pageextension|'
    r'reportextension|enumextension|permissionset|permissionsetextension|profile|pagecustomization|'
    r'controladdin|entitlement|profileextension|dotnet)[ \t]+(?:\d+[ \t]+)?(' + NAME + r')([^{\n]*)', re.M)
PROCEDURE = re.compile(r'(?<![\w".])(?:procedure|trigger)[ \t]+(' + NAME + r'(?:::' + NAME + r')?)')
DECLARATION = re.compile(
    r'(' + NAME + r'(?:\s*,\s*' + NAME + r')*)\s*:(?![:=])\s*(?:array\s*\[[^\]]*\]\s*of\s+)?'
    r'(?:(codeunit|record|page|testpage|report|xmlport|query|interface)[ \t]+(?:' + NAME + r'\s*\.\s*)*('
    + NAME + r'))?')
SOURCE_TABLE = re.compile(r'\bsourcetable\s*=\s*(?:' + NAME + r'\s*\.\s*)*(' + NAME + r')')
TEST_SUBTYPE = re.compile(r'(?<![\w"])subtype\s*=\s*test\s*;')
DATA_TEST = re.compile(r'\[\s*testdatasource\b')
# codeunit 75020..75024: XObjectProps.al reads their TestType and RequiredTestIsolation. 54940: a test codeunit used as a
# variable (ClearSharedCodeunitWalkShapesCall.al). A new entry also needs its id left out of codeunit_range in ci.yml.
NO_TEST_ON_PURPOSE = frozenset(("lt x iso none", "lt x iso disabled", "lt x iso codeunit", "lt x iso function",
                                "lt x iso default", "ws other test"))
ATTRIBUTES = re.compile(r'((?:\[[^\n]*\]\s*)*)(?:(?:local|internal|protected)\s+)?$')
HANDLERS = re.compile(r"handlerfunctions\s*\(\s*'([^'\n]*)'")
TEST = re.compile(r'\[\s*test\s*\]')
CODEUNIT_RUN = re.compile(r'(?<![\w".])codeunit\s*\.\s*run\s*\(\s*codeunit\s*::\s*(?:' + NAME
                          + r'\s*\.\s*)*(' + NAME + r')')
# A body as words: a member chain (`a.b`) is one word, a leading dot marks the member of an expression.
WORD = re.compile(r'(?:\.\s*)?' + NAME + r'(?:\s*\.\s*' + NAME + r')*|::|[()\[\];:,]')
SEGMENT = re.compile(NAME)
KEYWORDS = frozenset("begin end if then else case of while for foreach with do repeat until exit break "
                     "asserterror".split()) | frozenset(("(", ")", "[", "]", ";", ":", ",", "::"))
TYPE_KINDS = {"record": "table"}
ASSERTING_BUILTINS = frozenset(("error", "testfield", "fielderror"))
CLEARS = frozenset(("verify", "discard"))
NONE, KEEP = None, (False, True)


def unquote(name: str) -> str:
    return name.strip('"')


def clean(text: str) -> str:
    """Comments and strings out, line numbers kept."""
    def keep(m):
        return m.group(1) or m.group(2) or "''" if m.group(0)[0] != "/" else "\n" * m.group(0).count("\n")
    return NOISE.sub(keep, text)


def preprocess(text: str, take_last: bool) -> str:
    """Blank the directive lines and every branch of an #if but the chosen one."""
    out, stack = [], []
    lines = text.split("\n")
    # Index of the last branch of each #if, so "take_last" knows which one it is.
    last, open_ifs = {}, []
    for i, line in enumerate(lines):
        s = line.lstrip()
        if s.startswith("#if"):
            open_ifs.append([i])
        elif s.startswith(("#elif", "#else")) and open_ifs:
            open_ifs[-1].append(i)
        elif s.startswith("#endif") and open_ifs:
            branches = open_ifs.pop()
            last[branches[0]] = branches[-1]
    for i, line in enumerate(lines):
        s = line.lstrip()
        if s.startswith("#"):
            if s.startswith("#if"):
                wanted = last.get(i, i) if take_last else i
                stack.append([wanted, wanted == i])
            elif s.startswith(("#elif", "#else")) and stack:
                stack[-1][1] = stack[-1][0] == i
            elif s.startswith("#endif") and stack:
                stack.pop()
            out.append("")
        else:
            out.append(line if all(on for _, on in stack) else "")
    return "\n".join(out)


class Proc:
    def __init__(self, name, line):
        self.name, self.line, self.obj = name, line, None
        self.vars = {}          # name -> (kind, object name) or None
        self.nargs = 0
        self.tree = ("seq", [])
        self.test = False
        self.data_test = False
        self.handlers = []
        self.calls = []         # resolved targets: Proc, or (event, observer)
        self.asserts = False


class Obj:
    def __init__(self, kind, name, path, app):
        self.kind, self.path, self.app = kind, path, app
        self.title = unquote(name)
        self.name = self.title.lower()
        self.vars = {}
        self.procs = defaultdict(list)
        self.implements = []
        self.extends = None
        self.source_table = None
        self.line = 0
        self.test_codeunit = False


def declare(text, into):
    """Every `a, b: <type>` of text. -> how many names."""
    count = 0
    # One declaration per ";" or "(" part, so the regex is not tried at every word.
    for part in text.replace("(", ";").split(";"):
        m = ":" in part and DECLARATION.search(part)
        if not m:
            continue
        kind, target = m.group(2), m.group(3)
        value = (TYPE_KINDS.get(kind, kind), unquote(target)) if kind else None
        for name in m.group(1).split(","):
            into[unquote(name.strip())] = value
            count += 1
    return count


class Statements:
    """Words of one body -> tree of ("seq"|"if"|"case"|"loop"|...), call words kept."""

    def __init__(self, words):
        self.toks, self.i = words, 0

    def peek(self, *words):
        return self.i < len(self.toks) and self.toks[self.i] in words

    def take(self, word):
        if self.peek(word):
            self.i += 1

    def until(self, stops, colon=False):
        """An expression: words up to a stop word at bracket depth 0."""
        toks, start, level = self.toks, self.i, 0
        while self.i < len(toks):
            t = toks[self.i]
            if t == "(" or t == "[":
                level += 1
            elif t == ")" or t == "]":
                level -= 1
            elif level == 0 and (t == ";" or (colon and t == ":") or t in stops):
                break
            self.i += 1
        return ("expr", toks[start:self.i])
    def block(self, *ends):
        items = []
        while self.i < len(self.toks) and not self.peek(*ends):
            before = self.i
            items.append(self.statement())
            if self.i < len(self.toks) and self.toks[self.i] == ";":
                self.i += 1
            if self.i == before:
                self.i += 1
        return ("seq", items)

    def statement(self):
        if self.i >= len(self.toks) or self.toks[self.i] == ";":
            return ("seq", [])
        if self.peek("begin"):
            self.i += 1
            body = self.block("end")
            self.take("end")
            return body
        if self.peek("if"):
            self.i += 1
            cond = self.until(("then",))
            self.take("then")
            then = ("seq", []) if self.peek("else") else self.statement()
            other = ("seq", [])
            if self.peek("else"):
                self.i += 1
                other = self.statement()
            return ("if", cond, then, other)
        if self.peek("while", "for", "foreach", "with"):
            word = self.toks[self.i]
            self.i += 1
            cond = self.until(("do",))
            self.take("do")
            body = self.statement()
            if word == "with":
                return ("seq", [cond, body])
            return ("seq", [cond, ("loop", body)])
        if self.peek("repeat"):
            self.i += 1
            body = self.block("until")
            self.take("until")
            cond = self.until(("end", "else", "until"))
            return ("repeat", ("seq", [body, cond]))
        if self.peek("case"):
            self.i += 1
            subject = self.until(("of",))
            self.take("of")
            arms, other = [], None
            while self.i < len(self.toks) and not self.peek("end"):
                if self.peek("else"):
                    self.i += 1
                    other = self.block("end")
                    break
                before = self.i
                label = self.until((), colon=True)
                self.i += 1
                arms.append(("seq", [label, self.statement()]))
                if self.i < len(self.toks) and self.toks[self.i] == ";":
                    self.i += 1
                if self.i <= before:
                    self.i = before + 1
            self.take("end")
            return ("case", subject, arms, other if other is not None else ("seq", []))
        if self.peek("asserterror"):
            self.i += 1
            return ("asserterror", self.statement())
        if self.peek("exit"):
            self.i += 1
            return ("exit", self.until(("end", "else", "until")))
        if self.peek("break"):
            self.i += 1
            return ("break",)
        return self.until(("end", "else", "until"))


def app_of(path: Path, root: Path, cache: dict) -> str:
    d = path.parent
    if d not in cache:
        if (d / "app.json").is_file() or d == root:
            cache[d] = str(d)
        else:
            cache[d] = app_of(d, root, cache)
    return cache[d]


def calls_of(words, proc, names):
    """The call sites of one expression, in run order: (receiver, name, nargs, parens)."""
    out, stack = [], []          # stack: [call or None, arguments seen, commas]
    n = len(words)
    for i, word in enumerate(words):
        if word == "(" or word == "[":
            if not (stack and stack[-1][3] == i):
                stack.append([None, False, 0, i])
        elif word == ")" or word == "]":
            if stack:
                call, seen, commas, _ = stack.pop()
                if call:
                    out.append((call[0], call[1], commas + 1 if seen else 0, True))
        elif word == ",":
            if stack:
                stack[-1][2] += 1
        elif word not in KEYWORDS:
            if stack:
                stack[-1][1] = True
            if i and words[i - 1] == "::" or word[0] == ".":
                continue
            parts = SEGMENT.findall(word) if '"' in word else word.split(".")
            if len(parts) > 2:
                continue
            name = unquote(parts[-1].strip())
            if name not in names:
                continue
            receiver = unquote(parts[0].strip()) if len(parts) == 2 else None
            if name in ASSERTING_BUILTINS:
                proc.asserts = True
            parens = i + 1 < n and words[i + 1] == "("
            if parens:
                stack.append([(receiver, name), False, 0, i + 1])   # arguments run first
            else:
                out.append((receiver, name, 0, False))
    while stack:
        call = stack.pop()[0]
        if call:
            out.append((call[0], call[1], 0, True))
    return out


def reduce_tree(node, proc, names):
    """Expressions -> call sites; drop what calls nothing."""
    tag = node[0]
    if tag == "expr":
        return ("calls", calls_of(node[1], proc, names)) if node[1] else EMPTY
    if tag == "seq":
        items = [r for r in (reduce_tree(c, proc, names) for c in node[1]) if r != EMPTY]
        return items[0] if len(items) == 1 else ("seq", items)
    if tag == "if":
        parts = tuple(reduce_tree(c, proc, names) for c in node[1:])
        return EMPTY if all(p == EMPTY for p in parts) else ("if", *parts)
    if tag == "case":
        return ("case", reduce_tree(node[1], proc, names), [reduce_tree(a, proc, names) for a in node[2]],
                reduce_tree(node[3], proc, names))
    if tag == "break":
        return node
    if tag == "asserterror":
        proc.asserts = True
    child = reduce_tree(node[1], proc, names)
    return EMPTY if tag in ("loop", "repeat", "asserterror") and child == EMPTY else (tag, child)


EMPTY = ("seq", [])


def read_file(path, app, text, names):
    """One file -> its objects, procedures with call sites still unresolved."""
    shown = clean(text)
    low = shown.lower()
    if len(low) != len(shown):          # a character whose lower case is longer
        shown = low
    starts = list(OBJECT.finditer(low))
    objects, line, counted = [], 1, 0
    keep = names | KEYWORDS
    for n, m in enumerate(starts):
        end = starts[n + 1].start() if n + 1 < len(starts) else len(low)
        obj = Obj(m.group(1), shown[m.start(2):m.end(2)], path, app)
        obj.line = low.count("\n", 0, m.start()) + 1
        obj.test_codeunit = obj.kind == "codeunit" and bool(TEST_SUBTYPE.search(low, m.end(), end))
        objects.append(obj)
        words = SEGMENT.findall(m.group(3))
        if "implements" in words:
            obj.implements = [unquote(w) for w in words[words.index("implements") + 1:]]
        if "extends" in words[:-1]:
            obj.extends = unquote(words[words.index("extends") + 1])
        table = SOURCE_TABLE.search(low, m.end(), end)
        if table:
            obj.source_table = unquote(table.group(1))
        heads = list(PROCEDURE.finditer(low, m.end(), end))
        outside = m.end()               # where the text outside procedures starts
        for k, head in enumerate(heads):
            stop = heads[k + 1].start() if k + 1 < len(heads) else end
            between = low[outside:head.start()]
            declare(between, obj.vars)
            attributes = ATTRIBUTES.search(between[-600:]).group(1)
            line += low.count("\n", counted, head.start())
            counted = head.start()
            name = head.group(1).split("::")[-1]
            proc = Proc(unquote(name), line)
            proc.title = unquote(shown[head.end(1) - len(name):head.end(1)])
            proc.test = bool(TEST.search(attributes))
            proc.data_test = bool(DATA_TEST.search(attributes))
            for found in HANDLERS.findall(attributes):
                proc.handlers += [h.strip() for h in found.split(",") if h.strip()]
            obj.procs[proc.name].append(proc)
            begin = BEGIN.search(low, head.end(), stop)
            if not begin:
                outside = head.end()
                continue
            header = low[head.end():begin.start()]
            if header.lstrip().startswith("("):
                level = 0
                for at, ch in enumerate(header):
                    level += (ch == "(") - (ch == ")")
                    if level == 0 and ch == ")":
                        break
                proc.nargs = declare(header[:at], proc.vars)
                declare(header[at:], proc.vars)
            else:
                declare(header, proc.vars)
            body_end = end_of_body(low, begin.start(), stop)
            body = low[begin.start():body_end]
            runs = iter(CODEUNIT_RUN.findall(body))
            kept = [w for w in WORD.findall(body)
                    if w in keep or w[w.rfind(".") + 1:].strip() in names or (w[-1] == '"' and
                       unquote(SEGMENT.findall(w)[-1]) in names)]
            if CONTROL.search(body):
                proc.tree = reduce_tree(Statements(kept).statement(), proc, names)
            else:                   # straight-line code: only the call order matters
                calls = calls_of(kept, proc, names)
                if calls:
                    proc.tree = ("calls", calls)
            proc.runs = [unquote(r) for r in runs]
            outside = body_end
        declare(low[outside:end], obj.vars)
    return objects


CONTROL = re.compile(r'(?<![\w"])(?:if|case|while|for|foreach|repeat|exit|break|asserterror)(?![\w"])')
BEGIN = re.compile(r'(?<![\w".])begin(?![\w"])')
BLOCK = re.compile(r'"[^"\n]*"|(?<![\w])(begin|case|end)(?![\w])')


def end_of_body(text, start, stop):
    level = 0
    for m in BLOCK.finditer(text, start, stop):
        word = m.group(1)
        if word:
            level += -1 if word == "end" else 1
            if level == 0:
                return m.end()
    return stop


def procedure_names(item):
    low = clean(item[2]).lower()
    return {unquote(m.group(1).split("::")[-1]) for m in PROCEDURE.finditer(low)}


def sites(node):
    """Every unresolved call site under node."""
    tag = node[0]
    if tag == "calls":
        yield from node[1]
    elif tag == "seq":
        for child in node[1]:
            yield from sites(child)
    elif tag == "case":
        yield from sites(node[1])
        yield from sites(node[3])
        for arm in node[2]:
            yield from sites(arm)
    else:
        for child in node[1:]:
            yield from sites(child)


class Alternatives(tuple):
    """The targets one call can reach (overload, implementer, extension)."""


class Program:
    def __init__(self, objects):
        self.objects = objects
        self.by_name = defaultdict(list)
        self.implementers = defaultdict(list)
        self.extensions = defaultdict(list)
        self.procs = []
        for o in objects:
            self.by_name[(o.kind, o.name)].append(o)
            for iface in o.implements:
                self.implementers[iface].append(o)
            if o.extends:
                self.extensions[(o.kind.replace("extension", ""), o.extends)].append(o)
            for ps in o.procs.values():
                for p in ps:
                    p.obj = o
                    self.procs.append(p)
        self.observers = self.find_observers()
        for p in self.procs:
            p.calls = []
            p.resolved = self.resolve(p, p.tree)

    # -- resolution ---------------------------------------------------------

    def lookup(self, kind, name, app):
        """Objects a variable of this type can be, the same app's first."""
        if kind == "interface":
            return self.implementers.get(name, [])
        found = self.by_name.get((kind, name))
        if not found:
            return []
        near = [o for o in found if o.app == app]
        return (near or found) + self.extensions.get((kind, name), [])

    def find_observers(self):
        observers = set()
        for o in self.objects:
            expect, verify = o.procs.get("expect"), o.procs.get("verify")
            if not expect or not verify or any(p.test for p in expect + verify):
                continue
            if any(self.raises(p, set()) for p in expect):
                continue
            if any(self.raises(p, set()) for p in verify):
                observers.add(o)
        return observers

    def raises(self, proc, seen):
        """Can proc raise, itself or through a procedure of its own object?"""
        seen.add(proc)
        if proc.asserts:
            return True
        for receiver, name, _, _ in sites(proc.tree):
            var = receiver and (proc.vars.get(receiver) or proc.obj.vars.get(receiver))
            if var and var[0] == "codeunit" and "assert" in var[1]:
                return True
            if receiver in (None, "this") and name in proc.obj.procs:
                if any(q not in seen and self.raises(q, seen) for q in proc.obj.procs[name]):
                    return True
        return False

    def resolve(self, proc, node):
        """The tree with every call site replaced by its targets."""
        tag = node[0]
        if tag == "calls":
            calls = []
            for site in node[1]:
                targets = self.call(proc, *site)
                proc.calls += targets           # an Alternatives counts target by target
                if len(targets) > 1:
                    calls.append(Alternatives(targets))
                else:
                    calls += targets
            return ("calls", calls)
        if tag == "seq":
            items = []
            for child in node[1]:
                child = self.resolve(proc, child)
                if child[0] == "calls" and items and items[-1][0] == "calls":
                    items[-1][1].extend(child[1])
                else:
                    items.append(child)
            return items[0] if len(items) == 1 else ("seq", items)
        if tag == "if":
            return ("if", *(self.resolve(proc, c) for c in node[1:]))
        if tag == "case":
            return ("case", self.resolve(proc, node[1]), [self.resolve(proc, a) for a in node[2]],
                    self.resolve(proc, node[3]))
        if tag == "break":
            return node
        return (tag, self.resolve(proc, node[1]))

    def call(self, proc, receiver, name, nargs, parens):
        """The targets of one call site, or an empty list."""
        obj = proc.obj
        if receiver is None:
            if name == "error" and parens:
                return ["error"]
            if name in proc.vars or name not in obj.procs or (not parens and name in obj.vars):
                return []
            return self.targets(obj, name, nargs)
        if receiver == "this":
            return self.targets(obj, name, nargs)
        if receiver == "codeunit" and name == "run":
            return [p for target in proc.runs for o in self.lookup("codeunit", target, obj.app)
                    for p in o.procs.get("onrun", [])]
        var = proc.vars.get(receiver) or obj.vars.get(receiver)
        if not var and receiver in ("rec", "xrec"):
            var = ("table", obj.name if obj.kind == "table" else obj.source_table)
        if not var:
            return []
        kind, target = var
        if kind == "codeunit" and "assert" in target:
            proc.asserts = True
        out = []
        for o in self.lookup(kind, target, obj.app):
            if name in o.procs:
                out += self.targets(o, name, nargs)
            elif name == "run" and kind == "codeunit":
                out += o.procs.get("onrun", [])
        return out

    def targets(self, obj, name, nargs):
        if obj in self.observers and (name == "expect" or name in CLEARS):
            return [(name, obj)]
        procs = obj.procs.get(name, [])
        if len(procs) > 1:
            procs = [p for p in procs if p.nargs == nargs] or procs
        return list(procs)

    # -- analysis -------------------------------------------------------------

    def callers(self):
        callers = defaultdict(list)
        for p in self.procs:
            for c in p.calls:
                if isinstance(c, Proc):
                    callers[c].append(p)
        return callers

    def reaching(self, predicate, callers):
        """Procedures that satisfy predicate themselves or through a callee."""
        found = {p for p in self.procs if predicate(p)}
        todo = list(found)
        while todo:
            for p in callers[todo.pop()]:
                if p not in found:
                    found.add(p)
                    todo.append(p)
        return found


def effect(call, observer, summaries):
    """The transfer function of one resolved call, seen from observer."""
    if call == "error":
        return NONE
    if isinstance(call, Alternatives):
        result = NONE
        for one in call:
            result = join(result, effect(one, observer, summaries))
        return result
    if isinstance(call, tuple):
        if call[1] is not observer:
            return KEEP
        return (True, True) if call[0] == "expect" else (False, False)
    return summaries.get(call, KEEP)


# A transfer function on "there are unverified expectations":
# (gen, keep) means after = gen or (before and keep). NONE = never returns.
def then(a, b):
    if a is NONE or b is NONE:
        return NONE
    return (b[0] or (a[0] and b[1]), a[1] and b[1])


def join(a, b):
    if a is NONE:
        return b
    if b is NONE:
        return a
    return (a[0] or b[0], a[1] or b[1])


class Flow:
    """Result of running a node: fall through, `exit`, `break`."""

    def __init__(self, normal=KEEP, exit=NONE, brk=NONE):
        self.normal, self.exit, self.brk = normal, exit, brk

    def followed_by(self, other):
        return Flow(then(self.normal, other.normal),
                    join(self.exit, then(self.normal, other.exit)),
                    join(self.brk, then(self.normal, other.brk)))

    def __or__(self, other):
        return Flow(join(self.normal, other.normal), join(self.exit, other.exit),
                    join(self.brk, other.brk))


def run(node, observer, summaries):
    tag = node[0]
    if tag == "calls":
        state = KEEP
        for c in node[1]:
            state = then(state, effect(c, observer, summaries))
        return Flow(state)
    if tag == "seq":
        flow = Flow()
        for child in node[1]:
            flow = flow.followed_by(run(child, observer, summaries))
        return flow
    if tag == "if":
        return run(node[1], observer, summaries).followed_by(
            run(node[2], observer, summaries) | run(node[3], observer, summaries))
    if tag == "case":
        arms = run(node[3], observer, summaries)
        for arm in node[2]:
            arms = arms | run(arm, observer, summaries)
        return run(node[1], observer, summaries).followed_by(arms)
    if tag in ("loop", "repeat"):
        body = run(node[1], observer, summaries)
        many = body | body.followed_by(body)
        if tag == "loop":
            many = many | Flow()
        return Flow(join(many.normal, many.brk), many.exit)
    if tag == "asserterror":
        inner = run(node[1], observer, summaries)
        return Flow(inner.normal if inner.normal is not NONE else KEEP)
    if tag == "exit":
        flow = run(node[1], observer, summaries)
        return Flow(NONE, flow.normal)
    return Flow(NONE, NONE, KEEP)        # break


def summarize(program, relevant, observer, callers):
    """-> {procedure: transfer function}, the least fixed point over the call graph."""
    summaries = {p: NONE for p in relevant}
    order, seen = [], set()
    for root in program.procs:          # callees first, so most are computed once
        stack = [(root, False)]
        while stack:
            p, done = stack.pop()
            if done:
                order.append(p)
            elif p in relevant and p not in seen:
                seen.add(p)
                stack.append((p, True))
                stack += [(c, False) for c in p.calls if isinstance(c, Proc)]
    todo, queued = deque(order), set(order)
    while todo:
        p = todo.popleft()
        queued.discard(p)
        flow = run(p.resolved, observer, summaries)
        result = join(summaries[p], join(flow.normal, flow.exit))
        if result != summaries[p]:
            summaries[p] = result
            for c in callers.get(p, ()):
                if c in summaries and c not in queued:
                    queued.add(c)
                    todo.append(c)
    return summaries


def analyse(program):
    """-> (unverified: [(test, observer)], silent: [test], tests)."""
    tests = [p for p in program.procs if p.test]
    handlers = {t: [h for name in t.handlers for h in t.obj.procs.get(name, [])] for t in tests}
    unverified, expecting = [], set()
    callers = program.callers()
    events = defaultdict(set)
    for p in program.procs:
        for c in p.calls:
            if isinstance(c, tuple):
                events[c[1], c[0]].add(p)
    for observer in sorted(program.observers, key=lambda o: (o.path, o.name)):
        with_expect = program.reaching(events[observer, "expect"].__contains__, callers)
        clearing = events[observer, "verify"] | events[observer, "discard"]
        relevant = with_expect | program.reaching(clearing.__contains__, callers)
        summaries = summarize(program, relevant, observer, callers)
        for t in tests:
            chain = handlers[t] + [t]
            if not any(p in with_expect for p in chain):
                continue
            expecting.add(t)
            state = KEEP
            for p in chain:
                state = then(state, summaries.get(p, KEEP))
            if state is not NONE and state[0]:
                unverified.append((t, observer))
    verifying = set().union(*(events[o, "verify"] for o in program.observers))
    asserting = program.reaching(lambda p: p.asserts or p in verifying, callers)
    silent = [t for t in tests
              if t not in expecting and not any(p in asserting for p in handlers[t] + [t])]
    return unverified, silent, tests


def load(root: Path):
    files, apps = [], {}
    for al in sorted(root.rglob("*.al")):
        rel = al.relative_to(root)
        if {".git", ".worktrees", ".alpackages", "must-not-compile"} & set(rel.parts):
            continue
        try:
            text = al.read_text(encoding="utf-8-sig", errors="replace")
        except OSError as exc:
            print(f"::error file={rel}::could not be read: {exc}")
            raise SystemExit(1)
        files.append((rel.as_posix(), app_of(al, root, apps), text))
    return files


FILES, NAMES = [], frozenset()     # read by the forked workers


def names_of(index):
    return procedure_names(FILES[index])


def parse_one(index):
    """-> the objects of one file, once per preprocessor variant."""
    path, app, text = FILES[index]
    if "#" not in text:
        return [read_file(path, app, text, NAMES)]
    first, final = preprocess(text, False), preprocess(text, True)
    out = [read_file(path, app, first, NAMES)]
    if first != final:
        out.append(read_file(path, app, final, NAMES))
    return out


def parse_all(files):
    global FILES, NAMES
    FILES = files
    jobs = min(os.cpu_count() or 1, 16)
    order = sorted(range(len(files)), key=lambda i: -len(files[i][2]))
    forking = "fork" in multiprocessing.get_all_start_methods()
    if jobs == 1 or len(files) < 50 or not forking:
        NAMES = frozenset().union(ASSERTING_BUILTINS, {"run"}, *map(names_of, order))
        parsed = {i: parse_one(i) for i in order}
    else:
        fork = multiprocessing.get_context("fork")
        with ProcessPoolExecutor(jobs, mp_context=fork) as pool:
            NAMES = frozenset().union(ASSERTING_BUILTINS, {"run"}, *pool.map(names_of, order, chunksize=8))
        with ProcessPoolExecutor(jobs, mp_context=fork) as pool:      # forked again, to see NAMES
            parsed = dict(zip(order, pool.map(parse_one, order, chunksize=4)))
    return [parsed[i] for i in range(len(files))]


def without_a_test(parsed):
    """-> {(path, line, object)} of the test codeunits with no test in any preprocessor reading."""
    codeunits, tested = {}, set()
    for readings in parsed:
        for objects in readings:
            for o in objects:
                if o.test_codeunit and o.name not in NO_TEST_ON_PURPOSE:
                    codeunits[(o.path, o.name)] = (o.path, o.line, o.title)
                if any(p.test or p.data_test for procs in o.procs.values() for p in procs):
                    tested.add((o.path, o.name))
    return {found for key, found in codeunits.items() if key not in tested}


def check(files):
    """-> (unverified {(path, line, test, object): observer}, silent {...}, tests, observers,
    test codeunits without a test {(path, line, object)})."""
    unverified = {}
    # Millions of small objects and no cycles worth collecting: the collector only costs time.
    gc.disable()
    parsed = parse_all(files)
    # One program holds both readings of a file whose preprocessor branches differ.
    program = Program([o for readings in parsed for objects in readings for o in objects])
    bad, quiet, found = analyse(program)

    def key(t):
        return (t.obj.path, t.line, t.title, t.obj.title)

    for t, o in bad:
        unverified[key(t)] = o.title
    asserted = {key(t) for t in found} - {key(t) for t in quiet}
    silent = {key(t): None for t in quiet if key(t) not in asserted}
    tests = {key(t) for t in found}
    observers = {(o.path, o.name) for o in program.observers}
    return unverified, silent, tests, observers, without_a_test(parsed)


def main() -> int:
    root = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    unverified, silent, tests, observers, empty = check(load(root))

    if not tests or not observers:
        print(f"::error::{len(tests)} test(s) and {len(observers)} observer(s) found under {root}: "
              f"parsing broke or this is the wrong folder; refusing to pass vacuously")
        return 1

    for path, line, name, obj in sorted(silent):
        print(f"::warning file={path},line={line}::test {name} of \"{obj}\" records no expectation "
              f"and reaches no assertion")
    for (path, line, name, obj), observer in sorted(unverified.items()):
        print(f"::error file={path},line={line}::test {name} of \"{obj}\" reaches Expect of "
              f"\"{observer}\" and not its Verify on every such path, so the expectations are "
              f"never compared and the test is green whatever BC does. Call Verify().")
    for path, line, obj in sorted(empty):
        print(f"::error file={path},line={line}::\"{obj}\" is a test codeunit without a test: "
              f"add a [Test] procedure, remove Subtype = Test, or delete the codeunit")
    print(f"{len(tests)} test(s), {len(observers)} observer(s): {len(unverified)} unverified "
          f"(error), {len(silent)} without any assertion (warning), {len(empty)} test codeunit(s) "
          f"without a test (error)")
    return 1 if unverified or empty else 0


if __name__ == "__main__":
    status = main()
    sys.stdout.flush()
    gc.freeze()          # skip the final collection over every parsed procedure
    sys.exit(status)
