/**
 * Generative ANTLR4 grammar for source text accepted by mruby's source fuzzer.
 *
 * The start rule emits a complete Ruby program for oss-fuzz/mruby_fuzzer.c,
 * which passes its input directly to mrb_load_string().  The grammar follows
 * mruby's language surface (including its pattern-matching extensions) rather
 * than CRuby-only libraries or the PIR constructs from the Corundum grammar.
 *
 * The grammar is also used to parse existing Ruby tests, so it is written to
 * keep the parser decisions short.  What Ruby decides by looking at the
 * whitespace or at the previous token is decided in the lexer, which gives
 * different token types to the same characters:
 *
 *  - CMD_LBRACK, CMD_LPAREN, CMD_LBRACE, CMD_MINUS, CMD_PLUS, CMD_STAR,
 *    CMD_DSTAR, CMD_AMP, CMD_COLON2, CMD_DOT2 and CMD_DOT3 are the '[', '(',
 *    '{', '-', '+', '*', '**', '&', '::', '..' and '...' that start an operand: an array, a parenthesized
 *    expression, a hash, a unary operator, a splat, a block argument or a
 *    top-level constant (`foo [1]`, `foo -1`, `foo *args`, `foo &block`,
 *    `x = [1]`).  The plain ones are the index, the arguments in parentheses,
 *    the block, the binary operators and the scope (`foo[1]`, `foo(1)`,
 *    `foo { }`, `foo - 1`, `Foo::Bar`);
 *  - IF_MOD, UNLESS_MOD, WHILE_MOD, UNTIL_MOD and RESCUE_MOD are the
 *    modifiers that follow a value (`foo if bar`);
 *  - DO_CMD is the `do` that belongs to a command call without parentheses
 *    (`assert_raise TypeError do`), DO_COND is the optional `do` of a loop
 *    header (`while x do`), DO is every other block `do`;
 *  - the heredocs, whose body can follow in the next line, are folded into
 *    the newline token that ends the line of their opener.
 *
 * These duplicates are never matched by their own lexer rule, Ruby_Lexer.emit
 * changes the type of the token.  The generator uses the rules of the
 * duplicates as ordinary tokens.
 */
grammar Ruby;

@lexer::header {
import re
}

@lexer::members {
lastToken = None
nameToken = None
cmdArgs = False
loopCond = False
inDef = False
nested = ()
heredocs = ()
operandEnd = None

def reset(self):
    super().reset()
    self.lastToken = self.nameToken = None
    self.cmdArgs = self.loopCond = self.inDef = False
    self.nested = ()
    self.heredocs = ()

def prepare(self):
    cls = type(self)

    def group(*names):
        return frozenset(getattr(cls, name) for name in names)

    values = group(
        'IDENTIFIER', 'CONSTANT_IDENTIFIER', 'METHOD_IDENTIFIER', 'INSTANCE_VARIABLE', 'CLASS_VARIABLE',
        'GLOBAL_VARIABLE', 'NUMBERED_PARAMETER', 'INTEGER', 'FLOAT', 'RATIONAL', 'IMAGINARY', 'RATIONAL_IMAGINARY',
        'CHAR_LITERAL', 'SINGLE_QUOTED_STRING', 'DOUBLE_QUOTED_STRING', 'PERCENT_STRING', 'COMMAND_STRING',
        'REGEXP', 'PERCENT_REGEXP', 'PERCENT_COMMAND', 'PERCENT_SYMBOL', 'WORD_ARRAY', 'SYMBOL_ARRAY',
        'SYMBOL_STRING', 'INTERPOLATED_SYMBOL_STRING', 'SYMBOL_IDENTIFIER', 'SYMBOL_OPERATOR', 'HEREDOC',
        'SELF', 'NIL', 'TRUE', 'FALSE', 'PSEUDO_VARIABLE',
    )
    cls.argumentStart = values | group('LABEL', 'CMD_LBRACK', 'CMD_LPAREN', 'CMD_MINUS', 'CMD_PLUS', 'CMD_STAR', 'CMD_DSTAR', 'CMD_AMP', 'CMD_COLON2', 'CMD_DOT2', 'CMD_DOT3')
    cls.callees = group('IDENTIFIER', 'METHOD_IDENTIFIER')
    cls.commands = group('IDENTIFIER', 'METHOD_IDENTIFIER', 'SUPER')
    cls.callParens = group('IDENTIFIER', 'METHOD_IDENTIFIER', 'CONSTANT_IDENTIFIER', 'SUPER', 'YIELD', 'RBRACK')
    cls.blockBraces = group('IDENTIFIER', 'METHOD_IDENTIFIER', 'CONSTANT_IDENTIFIER', 'SUPER', 'ARROW', 'RPAREN')
    cls.names = group('DOT', 'SAFE_DOT', 'COLON2', 'DEF')
    cls.noOperand = cls.names | group('CLASS')
    cls.boundaries = group('NL', 'SEMICOLON')
    cls.openers = group('LPAREN', 'LBRACK', 'LBRACE')
    cls.closers = group('RPAREN', 'RBRACK', 'RBRACE')
    cls.modifierEnd = values | group('RPAREN', 'RBRACK', 'RBRACE', 'END', 'RETURN', 'BREAK', 'NEXT', 'REDO', 'RETRY', 'YIELD', 'SUPER')
    cls.modifiers = {cls.IF: cls.IF_MOD, cls.UNLESS: cls.UNLESS_MOD, cls.WHILE: cls.WHILE_MOD, cls.UNTIL: cls.UNTIL_MOD, cls.RESCUE: cls.RESCUE_MOD}
    cls.operators = {
        cls.MINUS: cls.CMD_MINUS, cls.PLUS: cls.CMD_PLUS, cls.STAR: cls.CMD_STAR, cls.DSTAR: cls.CMD_DSTAR,
        cls.AMP: cls.CMD_AMP, cls.COLON2: cls.CMD_COLON2, cls.DOT2: cls.CMD_DOT2, cls.DOT3: cls.CMD_DOT3,
    }
    cls.operandEnd = values | group('RPAREN', 'RBRACK', 'RBRACE', 'END')

def operandAllowed(self):
    # Called after the first character (after '<<' for the heredocs) of a token that is a regexp, a percent string,
    # a character or a heredoc: it is an operand when an operand can start there, and an operator when a value ends
    # there.  The predicates are not at the start of their rules on purpose: a predicate that is evaluated before
    # the first character keeps the lexer from caching its start state, which makes every token slow.
    # `foo /x/` is the one case when a value precedes an operand, because Ruby takes the name as a command if
    # a space follows only before.  After `def`, `.`, `::` and `class` these characters are method names or `<<`.
    previous = self.lastToken
    if previous is None:
        return True
    if self.operandEnd is None:
        self.prepare()
    kind = previous.type
    if kind in self.noOperand:
        return False
    if kind not in self.operandEnd:
        return True
    return kind in self.callees and previous.stop + 1 < self._tokenStartCharIndex and self._input.LA(1) not in (32, 9, 10, 12, 13, 61, -1)

def leadingDot(self):
    # The line break before a line that starts with `.foo` or `&.foo` is part of the expression, but not before `..`.
    first = self._input.LA(1)
    second = self._input.LA(2)
    return (first == 46 and second != 46) or (first == 38 and second == 46)

def valueEnd(self, previous):
    return previous is not None and (previous.type in self.operandEnd or previous is self.nameToken)

def enter(self):
    # The command call of the outer level goes on after the closing bracket, so its state is saved.
    self.nested += ((self.cmdArgs, self.loopCond),)
    self.cmdArgs = self.loopCond = False

def emit(self):
    token = super().emit()
    kind = original = token.type
    previous = self.lastToken
    self.lastToken = token
    if self.operandEnd is None:
        self.prepare()
    if original in self.closers:
        if self.nested:
            self.cmdArgs, self.loopCond = self.nested[-1]
            self.nested = self.nested[:-1]
        if original == self.RBRACK and previous is self.nameToken and previous.type == self.LBRACK:
            # The `]` of the method name `[]` or `[]=`.
            self.nameToken = token
        return token
    if kind in self.boundaries:
        # A line that goes on after a comma goes on with the arguments of the command call.
        if previous is None or previous.type != self.COMMA or kind != self.NL:
            self.cmdArgs = self.loopCond = False
        self.inDef = False
        return token
    if kind == self.DOUBLE_QUOTED_STRING and '#{' in token.text:
        # A heredoc can be opened inside an interpolation, its body follows the line of the string.
        for dash, quote, name in re.findall(r'#\{\s*<<([-~]?)([\'"]?)(\w+)\2', token.text):
            self.heredocs += ((name, bool(dash)),)
    if kind == self.HEREDOC_OPENER:
        # The body is skipped at the end of this line, see nextToken.
        text = token.text[2:]
        token.type = self.HEREDOC
        self.heredocs += ((text.lstrip('-~').strip('\'"'), text[:1] in ('-', '~')),)
        return token
    if previous is not None and previous.type in self.names:
        # The method names keep their types, as the `[]`, `+` or `class` in `def []`, `a.+(1)` or `a.class`.
        if kind != self.LPAREN or previous.type not in (self.DOT, self.SAFE_DOT):
            self.nameToken = token
        if kind == self.LPAREN and previous.type == self.DEF:
            token.type = self.CMD_LPAREN
        if original in self.openers:
            self.enter()
        return token
    gap = previous is not None and token.start > previous.stop + 1
    if token.text == '=' and previous is self.nameToken and previous.type == self.RBRACK and not gap:
        self.nameToken = token
        return token
    if kind in self.modifiers and previous is not None and (previous.type in self.modifierEnd or previous is self.nameToken):
        token.type = self.modifiers[kind]
    elif kind == self.DEF:
        self.inDef = True
    elif kind == self.DO:
        token.type = self.DO_COND if self.loopCond else self.DO_CMD if self.cmdArgs else self.DO
        self.cmdArgs = self.loopCond = False
    elif kind in (self.WHILE, self.UNTIL, self.FOR):
        self.loopCond = True
    elif kind == self.ARROW:
        self.cmdArgs = False
    else:
        # The brackets and the operators that start an operand have the CMD_ types, the others are calls, indexes
        # and binary operators, so the parser has nothing to guess in `foo(1)`, `foo [1]`, `a - 1` or `foo -1`.
        if kind == self.LPAREN:
            if self.inDef:
                self.inDef = False
            elif previous is None or not (previous.type == self.ARROW or (not gap and (previous is self.nameToken or previous.type in self.callParens))):
                token.type = self.CMD_LPAREN
        elif kind == self.LBRACK:
            if gap or not self.valueEnd(previous):
                token.type = self.CMD_LBRACK
        elif kind == self.LBRACE:
            if previous is None or not (previous.type in self.blockBraces or previous is self.nameToken):
                token.type = self.CMD_LBRACE
        elif kind in self.operators:
            if not self.valueEnd(previous) or ((previous.type in self.callees or (self.inDef and previous is self.nameToken)) and gap and self._input.LA(1) not in (32, 9, 10, 12, 13, -1)):
                token.type = self.operators[kind]
        if gap and previous.type in self.commands and token.type in self.argumentStart:
            self.cmdArgs = True
    if original in self.openers:
        self.enter()
    return token

def nextToken(self):
    while True:
        saved = (self.lastToken, self.cmdArgs, self.loopCond, self.inDef)
        token = super().nextToken()
        if token.type != self.NL:
            return token
        if not self.heredocs:
            if self.leadingDot():
                # The line break is skipped, the next line goes on with the expression of this one.  This is not
                # a lexer rule with a predicate, because that would have the lexer re-evaluate it in the comments.
                self.lastToken, self.cmdArgs, self.loopCond, self.inDef = saved
                continue
            return token
        # The bodies of the heredocs opened in this line follow the line break, and the newline token takes them
        # together with their terminators, so the tree gets back the whole text.
        data = self._input.strdata
        size = len(data)
        first = data.find('\n', token.start, token.stop + 1)
        if first >= 0:
            position = first + 1
            for name, indented in self.heredocs:
                while position < size:
                    end = data.find('\n', position)
                    if end < 0:
                        end = size
                    line = data[position:end].rstrip('\r')
                    if (line.strip() if indented else line) == name:
                        position += len(line)
                        break
                    position = end + 1
            position = min(position, size)
            # The line breaks after the terminator belong to the same token, as the NL rule would take them.
            position = re.compile(r'(?:\r?\n[ \t\f]*(?:#[^\r\n]*)?)*').match(data, position).end()
            self._interp.line += data.count('\n', first + 1, position)
            self._input.seek(position)
            token.stop = position - 1
            self.heredocs = ()
        return token
}

// The generation variant of ../Ruby.g4, which the fuzzers parse the seeds with. A generated program has at least one
// statement here (programBody), as an empty one tests nothing; the body of a class or a module may still be empty.
// The comment of a newline token (NL) and a heredoc (HEREDOC) end with a newline, so that the token after them is
// neither commented out nor written after the terminator of the heredoc: the BNF fuzzers write the tokens as they are.

program
    : programBody EOF
    ;

programBody
    : separators? definitionStatement (separators definitionStatement)* separators?
    ;

definitionBody
    : separators? (definitionStatement (separators definitionStatement)* separators?)?
    ;

definitionStatement
    : constantAssignment modifierClause*
    | statement
    ;

body
    : separators? (statement (separators statement)* separators?)?
    ;

flowBody
    : separators? (flowStatement (separators flowStatement)* separators?)?
    ;

statement
    : aliasStatement
    | undefStatement
    | multipleAssignment modifierClause*
    | returnExpression modifierClause*
    | expression modifierClause*
    ;

flowStatement
    : (BREAK | NEXT) (callArgumentsWithoutBlock | commandCall)? modifierClause*
    | REDO modifierClause*
    | flowIfExpression modifierClause*
    | flowUnlessExpression modifierClause*
    | flowBeginExpression modifierClause*
    | constantAssignment modifierClause*
    | {self._input.LA(1) not in (self.IF, self.UNLESS, self.BEGIN)}? statement
    ;

modifierClause
    : IF_MOD expression
    | UNLESS_MOD expression
    | WHILE_MOD expression
    | UNTIL_MOD expression
    | RESCUE_MOD expression
    ;

aliasStatement
    : 'alias' methodSymbol methodSymbol
    ;

undefStatement
    : 'undef' lineBreaks? methodSymbol (argumentComma methodSymbol)*
    ;

methodSymbol
    : methodName
    | symbolLiteral
    | GLOBAL_VARIABLE
    ;

returnExpression
    : RETURN (callArgumentsWithoutBlock | commandCall)?
    ;

methodDefinition
    : DEF (singletonReceiver (DOT | COLON2))? methodName
      (methodParameters | parameterList separators | separators)
      methodBody END
    ;

singletonReceiver
    : SELF
    | IDENTIFIER
    | CONSTANT_IDENTIFIER
    | INSTANCE_VARIABLE
    | CLASS_VARIABLE
    | GLOBAL_VARIABLE
    | NIL
    | TRUE
    | FALSE
    | CMD_LPAREN expression RPAREN
    ;

methodParameters
    : LPAREN lineBreaks? parameterList? lineBreaks? RPAREN
    ;

methodBody
    : body (rescueClause+ elseClause?)? ensureBody?
    ;

rescueClause
    : RESCUE exceptionList? exceptionVariable? thenKeyword rescueBody
    ;

rescueBody
    : separators? (rescueStatement (separators rescueStatement)* separators?)?
    ;

rescueStatement
    : RETRY modifierClause*
    | statement
    ;

exceptionList
    : CMD_STAR? argument (',' CMD_STAR? argument)*
    ;

exceptionVariable
    : '=>' assignable
    ;

ensureBody
    : 'ensure' body
    ;

flowEnsureBody
    : 'ensure' flowBody
    ;

classDefinition
    : 'class' ('<<' argument separators | classPath ('<' argument separators)?) definitionBody (rescueClause+ elseClause?)? flowEnsureBody? END
    ;

moduleDefinition
    : 'module' classPath definitionBody (rescueClause+ elseClause?)? flowEnsureBody? END
    ;

constantAssignment
    : constantPath assignmentOperator lineBreaks? (argument | commandCall)
    ;

assignmentOperator
    : '='
    | '+='
    | '-='
    | '*='
    | '/='
    | '%='
    | '**='
    | '&&='
    | '||='
    | '&='
    | '|='
    | '^='
    | '<<='
    | '>>='
    ;

multipleAssignment
    : multipleLeftHandSide '=' lineBreaks? (multipleRightHandSide | commandCall)
    ;

multipleLeftHandSide
    : assignable ',' (multipleLeftItem (',' multipleLeftItem)*)? ','?
    | CMD_STAR assignable? (',' multipleLeftItem)*
    ;

multipleLeftItem
    : assignable
    | CMD_STAR assignable?
    | CMD_LPAREN multipleLeftHandSide RPAREN
    ;

multipleRightHandSide
    : multipleRightHandItem (',' lineBreaks? multipleRightHandItem)* ','?
    ;

multipleRightHandItem
    : argument
    | CMD_STAR argument
    ;

assignable
    : assignableVariable
    | receiverExpression LBRACK indexArguments RBRACK
    | receiverExpression (DOT | SAFE_DOT) (IDENTIFIER | CONSTANT_IDENTIFIER)
    | receiverExpression COLON2 IDENTIFIER
    ;

assignableVariable
    : IDENTIFIER
    | INSTANCE_VARIABLE
    | CLASS_VARIABLE
    | GLOBAL_VARIABLE
    ;

// The arguments of an index or of an array; the line break before the closing bracket is taken by the last comma
// if there is one, so no line break has two ways to be matched.
indexArguments
    : lineBreaks? (callArgumentSequence (argumentComma | lineBreaks)?)?
    ;

forVariables
    : multipleLeftHandSide
    | assignable
    ;

// Ruby's `expr`: the operators and, or and not take command calls as operands, the rest of the operators do not.
expression
    : notExpression (('and' | 'or') lineBreaks? (notExpression | jumpExpression))*
    ;

// `x or return`, `x and break`: the jumps are not expressions, but they can be the last operand of and and or.
jumpExpression
    : returnExpression
    | (BREAK | NEXT) (callArgumentsWithoutBlock | commandCall)?
    | REDO
    | RETRY
    ;

notExpression
    : 'not' notExpression
    | commandCall
    | commandAssignment
    | splatAssignment
    | argument (('=>' | 'in') pattern)?
    ;

splatAssignment
    : assignable '=' lineBreaks? CMD_STAR argument (argumentComma multipleRightHandItem)*
    ;

// A command call is a call without parentheses and with arguments.  It is not an operand of the operators, and it
// is an argument only if it is the only one (`puts foo 1`), as in Ruby, so the arguments of the nested calls are
// never in doubt.
commandAssignment
    : assignable assignmentOperator lineBreaks? (commandCall | commandAssignment)
    ;

// Ruby's `arg` and `command_call`: what an argument, an array element, a hash value or a right-hand side can be.
// The assignment and the conditional operator are right-associative, and the operand of the conditional is a range.
argument
    : assignable assignmentOperator lineBreaks? argument
    | rangeExpression ('?' lineBreaks? argument ':' lineBreaks? argument)?
    ;

rangeExpression
    : (CMD_DOT2 | CMD_DOT3) binaryExpression
    | binaryExpression ((DOT2 | DOT3) binaryExpression?)?
    ;

// The binary operators from `*` to `||`, in the order of their precedence (highest first), all left-associative.
// They are one left-recursive rule rather than one rule for each precedence level, so that an operand is not nested
// into a node for every level above it, while the parse trees still reflect the precedence.  The rule is used only
// by rangeExpression: the assignment, the conditional and the ranges stay out of it, as they restrict their operands.
binaryExpression
    : binaryExpression (STAR | '/' | '%') lineBreaks? binaryExpression
    | binaryExpression (PLUS | MINUS) lineBreaks? binaryExpression
    | binaryExpression ('<<' | '>>') lineBreaks? binaryExpression
    | binaryExpression AMP lineBreaks? binaryExpression
    | binaryExpression ('|' | '^') lineBreaks? binaryExpression
    | binaryExpression ('<' | '<=' | '>' | '>=') lineBreaks? binaryExpression
    | binaryExpression ('<=>' | '==' | '===' | '!=' | '=~' | '!~') lineBreaks? binaryExpression
    | binaryExpression '&&' lineBreaks? binaryExpression
    | binaryExpression '||' lineBreaks? binaryExpression
    | negationExpression
    ;

// The unary minus binds weaker than the power (`-2 ** 2` is `-(2 ** 2)`), the other unary operators bind stronger.
negationExpression
    : CMD_MINUS negationExpression
    | unaryExpression (DSTAR lineBreaks? negationExpression)?
    ;

unaryExpression
    : ('!' | '~' | CMD_PLUS) unaryExpression
    | primaryExpression callSuffix*
    ;

primaryExpression
    : methodCall
    | lambdaExpression
    | receiverLiteral
    | pseudoVariable
    | variable
    | absoluteConstantPath
    | arrayLiteral
    | hashLiteral
    | parenthesizedExpression
    | beginExpression
    | ifExpression
    | unlessExpression
    | whileExpression
    | untilExpression
    | forExpression
    | caseExpression
    | superExpression
    | yieldExpression
    | classDefinition
    | moduleDefinition
    | methodDefinition
    ;

methodCall
    : callableMethod callArgumentsWithParentheses? callBlock?
    ;

callSuffix
    : LBRACK indexArguments RBRACK
    | (DOT | SAFE_DOT | COLON2) lineBreaks? receiverMethod callArgumentsWithParentheses? callBlock?
    | (DOT | SAFE_DOT) callArgumentsWithParentheses callBlock?
    ;

// A receiver chain without blocks: what can stand before the last [], . or :: of an assignment or of a command call.
receiverExpression
    : receiverPrimary receiverSuffix*
    ;

receiverPrimary
    : callableMethod callArgumentsWithParentheses?
    | receiverLiteral
    | pseudoVariable
    | variable
    | absoluteConstantPath
    | arrayLiteral
    | hashLiteral
    | parenthesizedExpression
    ;

receiverSuffix
    : LBRACK indexArguments RBRACK
    | (DOT | SAFE_DOT | COLON2) lineBreaks? receiverMethod callArgumentsWithParentheses?
    | (DOT | SAFE_DOT) callArgumentsWithParentheses
    ;

commandCall
    : command commandBlock?
    ;

// The block of nested commands (`puts foo 1 do end`) belongs to the outer one, as in Ruby.
command
    : callableMethod commandArguments
    | receiverExpression (DOT | SAFE_DOT | COLON2) receiverMethod commandArguments
    | SUPER commandArguments
    | YIELD commandArguments
    ;

superExpression
    : SUPER callArgumentsWithParentheses? callBlock?
    ;

yieldExpression
    : YIELD callArgumentsWithParentheses?
    ;

parenthesizedExpression
    : CMD_LPAREN body RPAREN
    ;

beginExpression
    : BEGIN methodBody END
    ;

ifExpression
    : IF expression thenKeyword body elsifClause* elseClause? END
    ;

elsifClause
    : 'elsif' expression thenKeyword body
    ;

// What ends the condition of the if, unless, when, in and rescue.  It is not optional, so a statement never follows
// an expression directly, and the parser knows at the end of the expression that the statement is over.
thenKeyword
    : 'then'
    | separators 'then'?
    ;

loopKeyword
    : DO_COND
    | separators
    ;

elseClause
    : 'else' body
    ;

unlessExpression
    : UNLESS expression thenKeyword body elseClause? END
    ;

whileExpression
    : WHILE expression loopKeyword flowBody END
    ;

untilExpression
    : UNTIL expression loopKeyword flowBody END
    ;

forExpression
    : FOR forVariables 'in' expression loopKeyword flowBody END
    ;

caseExpression
    : 'case' expression? separators (whenClause+ | inClause+) flowElseClause? END
    ;

whenClause
    : 'when' whenArgument (argumentComma whenArgument)* thenKeyword flowBody
    ;

whenArgument
    : argument
    | CMD_STAR argument
    ;

inClause
    : 'in' pattern ((IF_MOD | UNLESS_MOD) expression)? thenKeyword flowBody
    ;

lambdaExpression
    : ARROW lambdaParameters? lambdaBody
    ;

lambdaParameters
    : LPAREN lineBreaks? parameterList? lineBreaks? RPAREN
    | lambdaBareParameter (',' lambdaBareParameter)*
    ;

// Without the parentheses there are no defaults, because the default value would run into the body of the lambda.
lambdaBareParameter
    : IDENTIFIER
    | CMD_STAR IDENTIFIER?
    | CMD_AMP IDENTIFIER
    ;

lambdaBody
    : LBRACE flowBody RBRACE
    | DO blockBody END
    ;

// The statements of the blocks, the loops and the clauses of case allow break, next and redo, the other bodies do not.
flowIfExpression
    : IF expression thenKeyword flowBody flowElsifClause* flowElseClause? END
    ;

flowElsifClause
    : 'elsif' expression thenKeyword flowBody
    ;

flowElseClause
    : 'else' flowBody
    ;

flowUnlessExpression
    : UNLESS expression thenKeyword flowBody flowElseClause? END
    ;

flowBeginExpression
    : BEGIN flowBody (flowRescueClause+ flowElseClause?)? flowEnsureBody? END
    ;

flowRescueClause
    : RESCUE exceptionList? exceptionVariable? thenKeyword flowRescueBody
    ;

flowRescueBody
    : separators? (flowRescueStatement (separators flowRescueStatement)* separators?)?
    ;

flowRescueStatement
    : RETRY modifierClause*
    | flowStatement
    ;

callableMethod
    : IDENTIFIER
    | CONSTANT_IDENTIFIER
    | METHOD_IDENTIFIER
    ;

receiverMethod
    : callableMethod
    | keywordMethodName
    | operatorMethod
    ;

callArgumentsWithParentheses
    : LPAREN lineBreaks? callArguments? RPAREN
    ;

commandArguments
    : callArgumentSequence (argumentComma blockArgument)?
    | blockArgument
    | command
    ;

callArguments
    : callArgumentSequence (argumentComma (blockArgument lineBreaks?)? | lineBreaks)?
    | blockArgument lineBreaks?
    | commandCall lineBreaks?
    ;

callArgumentsWithoutBlock
    : callArgumentSequence
    ;

callArgumentSequence
    : positionalCallArgument (argumentComma positionalCallArgument)*
      (argumentComma keywordCallArgument (argumentComma keywordCallArgument)*)?
    | keywordCallArgument (argumentComma keywordCallArgument)*
    ;

argumentComma
    : ',' lineBreaks?
    ;

positionalCallArgument
    : argument ('=>' argument)?
    | CMD_STAR argument
    ;

keywordCallArgument
    : LABEL argument
    | CMD_DSTAR argument
    ;

blockArgument
    : CMD_AMP argument
    ;

callBlock
    : braceBlock
    | doBlock
    ;

commandBlock
    : DO_CMD blockParameters? blockBody END
    ;

// The do blocks can have rescue, else and ensure clauses of their own.
blockBody
    : flowBody (flowRescueClause+ flowElseClause?)? flowEnsureBody?
    ;

braceBlock
    : LBRACE blockParameters? flowBody RBRACE
    ;

doBlock
    : DO blockParameters? blockBody END
    ;

blockParameters
    : '|' parameterList? blockLocalVariables? '|'
    | '||'
    ;

blockLocalVariables
    : SEMICOLON IDENTIFIER (',' IDENTIFIER)*
    ;

parameterList
    : positionalParameters (argumentComma keywordParameters)? (argumentComma keywordRestParameter)? (argumentComma blockParameter)?
    | keywordParameters (argumentComma keywordRestParameter)? (argumentComma blockParameter)?
    | keywordRestParameter (argumentComma blockParameter)?
    | blockParameter
    ;

positionalParameters
    : requiredParameters (argumentComma ((optionalParameters (argumentComma restParameter)? | restParameter) (argumentComma requiredParameters)?))?
    | optionalParameters (argumentComma restParameter)? (argumentComma requiredParameters)?
    | restParameter (argumentComma requiredParameters)?
    ;

requiredParameters
    : parameter (argumentComma parameter)*
    ;

optionalParameters
    : optionalParameter (argumentComma optionalParameter)*
    ;

parameter
    : IDENTIFIER
    | CMD_LPAREN destructuredParameters RPAREN
    ;

destructuredParameters
    : parameter (',' parameter)* (',' CMD_STAR IDENTIFIER? (',' parameter)*)?
    | CMD_STAR IDENTIFIER? (',' parameter)*
    ;

optionalParameter
    : IDENTIFIER '=' argument
    ;

restParameter
    : CMD_STAR IDENTIFIER?
    ;

keywordParameters
    : keywordParameter (argumentComma keywordParameter)*
    ;

keywordParameter
    : LABEL argument?
    ;

keywordRestParameter
    : CMD_DSTAR IDENTIFIER?
    ;

blockParameter
    : CMD_AMP IDENTIFIER?
    ;

pattern
    : asPattern ('|' asPattern)*
    ;

asPattern
    : primaryPattern ('=>' IDENTIFIER)?
    ;

primaryPattern
    : literalPattern
    | IDENTIFIER
    | constantPath (LPAREN patternArguments? RPAREN | LBRACK patternArguments? RBRACK)?
    | arrayPattern
    | hashPattern
    | CMD_LPAREN pattern RPAREN
    ;

literalPattern
    : numericLiteral
    | stringLiteral
    | symbolLiteral
    | NIL
    | TRUE
    | FALSE
    ;

patternArguments
    : pattern (',' pattern)* (',' patternRest)? ','?
    | patternRest ','?
    ;

patternRest
    : CMD_STAR IDENTIFIER?
    ;

arrayPattern
    : CMD_LBRACK patternArguments? RBRACK
    ;

hashPattern
    : CMD_LBRACE hashPatternElements? RBRACE
    ;

hashPatternElements
    : hashPatternElement (',' hashPatternElement)* (',' hashPatternRest)? ','?
    | hashPatternRest ','?
    ;

hashPatternElement
    : LABEL pattern?
    ;

hashPatternRest
    : CMD_DSTAR IDENTIFIER?
    | CMD_DSTAR NIL
    ;

arrayLiteral
    : CMD_LBRACK indexArguments RBRACK
    | WORD_ARRAY
    | SYMBOL_ARRAY
    ;

hashLiteral
    : CMD_LBRACE lineBreaks? hashElements? RBRACE
    ;

hashElements
    : hashElement (argumentComma hashElement)* (argumentComma | lineBreaks)?
    ;

hashElement
    : argument '=>' argument
    | LABEL argument
    | CMD_DSTAR argument
    ;

receiverLiteral
    : numericLiteral
    | stringLiteral
    | symbolLiteral
    | regularExpression
    | commandString
    | HEREDOC
    | NIL
    | TRUE
    | FALSE
    ;

numericLiteral
    : INTEGER
    | FLOAT
    | RATIONAL
    | IMAGINARY
    | RATIONAL_IMAGINARY
    | CHAR_LITERAL
    ;

stringLiteral
    : (SINGLE_QUOTED_STRING | DOUBLE_QUOTED_STRING | PERCENT_STRING)+
    ;

symbolLiteral
    : SYMBOL_IDENTIFIER
    | SYMBOL_OPERATOR
    | SYMBOL_STRING
    | INTERPOLATED_SYMBOL_STRING
    | PERCENT_SYMBOL
    ;

regularExpression
    : REGEXP
    | PERCENT_REGEXP
    ;

commandString
    : COMMAND_STRING
    | PERCENT_COMMAND
    ;

pseudoVariable
    : SELF
    | PSEUDO_VARIABLE
    ;

variable
    : NUMBERED_PARAMETER
    | INSTANCE_VARIABLE
    | CLASS_VARIABLE
    | GLOBAL_VARIABLE
    ;

absoluteConstantPath
    : CMD_COLON2 CONSTANT_IDENTIFIER (COLON2 CONSTANT_IDENTIFIER)*
    ;

classPath
    : constantPath
    | (receiverLiteral | arrayLiteral) COLON2 CONSTANT_IDENTIFIER
    ;

constantPath
    : CMD_COLON2? CONSTANT_IDENTIFIER (COLON2 CONSTANT_IDENTIFIER)*
    ;

methodName
    : IDENTIFIER '='?
    | CONSTANT_IDENTIFIER
    | METHOD_IDENTIFIER
    | operatorMethod
    | keywordMethodName
    ;

keywordMethodName
    : 'class'
    | 'module'
    | DEF
    | BEGIN
    | IF
    | UNLESS
    | WHILE
    | UNTIL
    | FOR
    | 'undef'
    | RESCUE
    | 'ensure'
    | END
    | 'then'
    | 'elsif'
    | 'else'
    | 'case'
    | 'when'
    | BREAK
    | NEXT
    | REDO
    | RETRY
    | 'in'
    | DO
    | RETURN
    | YIELD
    | SUPER
    | SELF
    | NIL
    | TRUE
    | FALSE
    | 'and'
    | 'or'
    | 'not'
    | 'alias'
    ;

operatorMethod
    : PLUS
    | MINUS
    | STAR
    | '/'
    | '%'
    | DSTAR
    | AMP
    | '|'
    | '^'
    | '<<'
    | '>>'
    | '<=>'
    | '=='
    | '==='
    | '<'
    | '<='
    | '>'
    | '>='
    | '=~'
    | '!~'
    | '!='
    | '!'
    | '~'
    | BACKTICK
    | (PLUS | MINUS | '!' | '~') AT
    | LBRACK RBRACK '='?
    ;

separators
    : (NL | SEMICOLON)+
    ;

lineBreaks
    : NL
    ;

DEF : 'def' ;
CLASS : 'class' ;
BEGIN : 'begin' ;
END : 'end' ;
IF : 'if' ;
IF_MOD : 'if' ;
UNLESS : 'unless' ;
UNLESS_MOD : 'unless' ;
WHILE : 'while' ;
WHILE_MOD : 'while' ;
UNTIL : 'until' ;
UNTIL_MOD : 'until' ;
FOR : 'for' ;
RESCUE : 'rescue' ;
RESCUE_MOD : 'rescue' ;
DO : 'do' ;
DO_CMD : 'do' ;
DO_COND : 'do' ;
SELF : 'self' ;
NIL : 'nil' ;
TRUE : 'true' ;
FALSE : 'false' ;
PSEUDO_VARIABLE : '__FILE__' | '__LINE__' | '__ENCODING__' ;
RETURN : 'return' ;
BREAK : 'break' ;
NEXT : 'next' ;
REDO : 'redo' ;
RETRY : 'retry' ;
YIELD : 'yield' ;
SUPER : 'super' ;

COMMA : ',' ;
DOT3 : '...' ;
CMD_DOT3 : '...' ;
DOT2 : '..' ;
CMD_DOT2 : '..' ;
DOT : '.' ;
SAFE_DOT : '&.' ;
COLON2 : '::' ;
CMD_COLON2 : '::' ;
ARROW : '->' ;
LPAREN : '(' ;
CMD_LPAREN : '(' ;
RPAREN : ')' ;
LBRACK : '[' ;
CMD_LBRACK : '[' ;
RBRACK : ']' ;
LBRACE : '{' ;
CMD_LBRACE : '{' ;
RBRACE : '}' ;
MINUS : '-' ;
CMD_MINUS : '-' ;
PLUS : '+' ;
CMD_PLUS : '+' ;
STAR : '*' ;
CMD_STAR : '*' ;
DSTAR : '**' ;
CMD_DSTAR : '**' ;
AMP : '&' ;
CMD_AMP : '&' ;
AT : '@' ;

HEREDOC
    : '<<' {self.operandAllowed()}?
      ( ('RUBY' | '\'RUBY\'') '\r'? '\n' .*? '\r'? '\n' 'RUBY' '\r'? '\n'
      | ('EOS' | '\'EOS\'') '\r'? '\n' .*? '\r'? '\n' 'EOS' '\r'? '\n'
      )
    ;

HEREDOC_OPENER
    : '<<' {self.operandAllowed()}? [-~]? ( [A-Za-z_] [A-Za-z0-9_]* | '\'' ~['\r\n]+ '\'' | '"' ~["\r\n]+ '"' )
    ;

WORD_ARRAY
    : '%w(' ParenthesizedPercentCharacter* ')'
    | '%w[' BracketedPercentCharacter* ']'
    | '%w{' BracedPercentCharacter* '}'
    | '%w<' AngledPercentCharacter* '>'
    | '%w!' BangPercentCharacter* '!'
    | '%w/' SlashPercentCharacter* '/'
    | '%W(' InterpolatedParenthesizedPercentCharacter* ')'
    | '%W[' InterpolatedBracketedPercentCharacter* ']'
    | '%W{' InterpolatedBracedPercentCharacter* '}'
    | '%W<' InterpolatedAngledPercentCharacter* '>'
    | '%W!' InterpolatedBangPercentCharacter* '!'
    | '%W/' InterpolatedSlashPercentCharacter* '/'
    ;

SYMBOL_ARRAY
    : '%i(' ParenthesizedPercentCharacter* ')'
    | '%i[' BracketedPercentCharacter* ']'
    | '%i{' BracedPercentCharacter* '}'
    | '%i<' AngledPercentCharacter* '>'
    | '%i!' BangPercentCharacter* '!'
    | '%i/' SlashPercentCharacter* '/'
    | '%I(' InterpolatedParenthesizedPercentCharacter* ')'
    | '%I[' InterpolatedBracketedPercentCharacter* ']'
    | '%I{' InterpolatedBracedPercentCharacter* '}'
    | '%I<' InterpolatedAngledPercentCharacter* '>'
    | '%I!' InterpolatedBangPercentCharacter* '!'
    | '%I/' InterpolatedSlashPercentCharacter* '/'
    ;

PERCENT_STRING
    : '%' {self.operandAllowed()}?
      ( '(' InterpolatedParenthesizedPercentCharacter* ')'
      | '[' InterpolatedBracketedPercentCharacter* ']'
      | '{' InterpolatedBracedPercentCharacter* '}'
      | '<' InterpolatedAngledPercentCharacter* '>'
      | '!' InterpolatedBangPercentCharacter* '!'
      | 'q(' ParenthesizedPercentCharacter* ')'
      | 'q[' BracketedPercentCharacter* ']'
      | 'q{' BracedPercentCharacter* '}'
      | 'q<' AngledPercentCharacter* '>'
      | 'q!' BangPercentCharacter* '!'
      | 'q/' SlashPercentCharacter* '/'
      | 'Q(' InterpolatedParenthesizedPercentCharacter* ')'
      | 'Q[' InterpolatedBracketedPercentCharacter* ']'
      | 'Q{' InterpolatedBracedPercentCharacter* '}'
      | 'Q<' InterpolatedAngledPercentCharacter* '>'
      | 'Q!' InterpolatedBangPercentCharacter* '!'
      | 'Q/' InterpolatedSlashPercentCharacter* '/'
      )
    ;

PERCENT_REGEXP
    : '%r(' InterpolatedRegexpCharacter* ')' [imxouns]*
    | '%r[' InterpolatedRegexpCharacter* ']' [imxouns]*
    | '%r{' InterpolatedRegexpCharacter* '}' [imxouns]*
    | '%r<' InterpolatedRegexpCharacter* '>' [imxouns]*
    | '%r!' InterpolatedRegexpCharacter* '!' [imxouns]*
    ;

PERCENT_COMMAND
    : '%x(' InterpolatedParenthesizedPercentCharacter* ')'
    | '%x[' InterpolatedBracketedPercentCharacter* ']'
    | '%x{' InterpolatedBracedPercentCharacter* '}'
    | '%x<' InterpolatedAngledPercentCharacter* '>'
    | '%x!' InterpolatedBangPercentCharacter* '!'
    | '%x/' InterpolatedSlashPercentCharacter* '/'
    ;

PERCENT_SYMBOL
    : '%s(' ParenthesizedPercentCharacter* ')'
    | '%s[' BracketedPercentCharacter* ']'
    | '%s{' BracedPercentCharacter* '}'
    | '%s<' AngledPercentCharacter* '>'
    | '%s!' BangPercentCharacter* '!'
    | '%s/' SlashPercentCharacter* '/'
    ;

SINGLE_QUOTED_STRING
    : '\'' SingleQuotedCharacter* '\''
    ;

DOUBLE_QUOTED_STRING
    : '"' InterpolatedDoubleQuotedCharacter* '"'
    ;

SYMBOL_STRING
    : ':"' DoubleQuotedCharacter* '"'
    | ':\'' SingleQuotedCharacter* '\''
    ;

INTERPOLATED_SYMBOL_STRING
    : ':"' InterpolatedDoubleQuotedCharacter* '"'
    ;

COMMAND_STRING
    : '`' {self.lastToken is None or self.lastToken.type != self.DEF}? InterpolatedCommandCharacter* '`'
    ;

BACKTICK
    : '`'
    ;

REGEXP
    : '/' {self.operandAllowed()}? InterpolatedRegexpCharacter+ '/' [imxouns]*
    ;

SYMBOL_IDENTIFIER
    : ':' [a-zA-Z_] [a-zA-Z_0-9]* [!?]?
    | ':' [a-zA-Z_] [a-zA-Z_0-9]* '=' {self._input.LA(1) != 62}?
    | ':@' '@'? [a-zA-Z_] [a-zA-Z_0-9]*
    | ':$' [a-zA-Z_] [a-zA-Z_0-9]*
    ;

SYMBOL_OPERATOR
    : ':' ('+' | '-' | '*' | '/' | '%' | '**' | '&' | '|' | '^' | '<<'
      | '>>' | '<=>' | '==' | '===' | '<' | '<=' | '>' | '>=' | '=~'
      | '!~' | '!=' | '!' | '[]' | '[]=' | '+@' | '-@' | '!@' | '~@' | '~' | '`')
    ;

RATIONAL_IMAGINARY
    : NumericCore 'ri'
    ;

RATIONAL
    : NumericCore 'r'
    ;

IMAGINARY
    : NumericCore 'i'
    ;

CHAR_LITERAL
    : '?' {self.operandAllowed()}? (BackslashEscape | ~[\\ \t\f\r\n])
    ;

FLOAT
    : DecimalDigits '.' DecimalDigits ExponentPart?
    | DecimalDigits ExponentPart
    ;

INTEGER
    : '0' [xX] HexDigits
    | '0' [bB] BinaryDigits
    | '0' [oO] OctalDigits
    | '0' [dD] DecimalDigits
    | DecimalDigits
    ;

NUMBERED_PARAMETER
    : '_' [1-9]
    ;

LABEL
    : [a-zA-Z_] [a-zA-Z_0-9]* ':' {self._input.LA(1) != 58}?
    ;

CLASS_VARIABLE
    : '@@' [a-zA-Z_] [a-zA-Z_0-9]*
    ;

INSTANCE_VARIABLE
    : '@' [a-zA-Z_] [a-zA-Z_0-9]*
    ;

GLOBAL_VARIABLE
    : '$' [a-zA-Z_] [a-zA-Z_0-9]*
    | '$-' [a-zA-Z0-9_]
    | '$' [!@&`'+~=/\\,;.<>_*$?:"]
    | '$' [0-9]+
    ;

// The identifiers are followed by the public names of the default gembox of mruby, so that the
// generated code calls what mruby provides. Every name matches the first alternative, so the
// rules match the same strings with or without them.
METHOD_IDENTIFIER
    : (
        [a-zA-Z_] [a-zA-Z_0-9]* [!?]
        | '__empty_range?'
        | '__errno_defined?'
        | '__method_recursive?'
        | '__start_with?'
        | '__uniq!'
        | 'absolute_path?'
        | 'add?'
        | 'alive?'
        | 'all?'
        | 'allbits?'
        | 'any?'
        | 'anybits?'
        | 'ascii_only?'
        | 'autoclose?'
        | 'between?'
        | 'block_given?'
        | 'capitalize!'
        | 'casecmp?'
        | 'casefold?'
        | 'chomp!'
        | 'chop!'
        | 'class_variable_defined?'
        | 'close_on_exec?'
        | 'closed?'
        | 'collect!'
        | 'compact!'
        | 'const_defined?'
        | 'coredump?'
        | 'cover?'
        | 'delete!'
        | 'delete?'
        | 'delete_prefix!'
        | 'delete_suffix!'
        | 'directory?'
        | 'disjoint?'
        | 'downcase!'
        | 'dst?'
        | 'empty?'
        | 'end_with?'
        | 'eof?'
        | 'eql?'
        | 'equal?'
        | 'even?'
        | 'exclude_end?'
        | 'exist?'
        | 'exists?'
        | 'exited?'
        | 'file?'
        | 'filter!'
        | 'finite?'
        | 'flatten!'
        | 'friday?'
        | 'frozen?'
        | 'gmt?'
        | 'gsub!'
        | 'has_key?'
        | 'has_value?'
        | 'include?'
        | 'include_all?'
        | 'include_any?'
        | 'infinite?'
        | 'instance_of?'
        | 'instance_variable_defined?'
        | 'integer?'
        | 'intersect?'
        | 'ip?'
        | 'ipv4?'
        | 'ipv6?'
        | 'is_a?'
        | 'iterator?'
        | 'key?'
        | 'keyword_init?'
        | 'kind_of?'
        | 'lambda?'
        | 'local_variable_defined?'
        | 'lstrip!'
        | 'map!'
        | 'match?'
        | 'member?'
        | 'merge!'
        | 'method_defined?'
        | 'monday?'
        | 'nan?'
        | 'negative?'
        | 'next!'
        | 'nil?'
        | 'nobits?'
        | 'none?'
        | 'nonzero?'
        | 'odd?'
        | 'one?'
        | 'overlap?'
        | 'pipe?'
        | 'positive?'
        | 'private_method_defined?'
        | 'proper_subset?'
        | 'proper_superset?'
        | 'protected_method_defined?'
        | 'public_method_defined?'
        | 'real?'
        | 'reject!'
        | 'respond_to?'
        | 'reverse!'
        | 'rotate!'
        | 'rstrip!'
        | 'saturday?'
        | 'select!'
        | 'shuffle!'
        | 'signaled?'
        | 'singleton_class?'
        | 'size?'
        | 'slice!'
        | 'socket?'
        | 'sort!'
        | 'sort_by!'
        | 'squeeze!'
        | 'start_with?'
        | 'stopped?'
        | 'strip!'
        | 'sub!'
        | 'subset?'
        | 'succ!'
        | 'success?'
        | 'sunday?'
        | 'superset?'
        | 'swapcase!'
        | 'symlink?'
        | 'thursday?'
        | 'tr!'
        | 'tr_s!'
        | 'transform_keys!'
        | 'transform_values!'
        | 'tty?'
        | 'tuesday?'
        | 'uniq!'
        | 'unix?'
        | 'upcase!'
        | 'utc?'
        | 'value?'
        | 'wednesday?'
        | 'zero?'
    ) {self._input.LA(1) != 61 or self._input.LA(2) in (61, 62, 126)}?
    ;

CONSTANT_IDENTIFIER
    : [A-Z] [a-zA-Z_0-9]*
    | 'AF_INET'
    | 'AF_INET6'
    | 'AF_LINK'
    | 'AF_LOCAL'
    | 'AF_MAX'
    | 'AF_ROUTE'
    | 'AF_UNIX'
    | 'AF_UNSPEC'
    | 'AI_CANONNAME'
    | 'AI_NUMERICHOST'
    | 'AI_NUMERICSERV'
    | 'AI_PASSIVE'
    | 'ALT_SEPARATOR'
    | 'APPEND'
    | 'ARGV'
    | 'Addrinfo'
    | 'ArgumentError'
    | 'Array'
    | 'BINARY'
    | 'BasicObject'
    | 'BasicSocket'
    | 'Binding'
    | 'CLOCK_MONOTONIC'
    | 'CLOCK_PROCESS_CPUTIME_ID'
    | 'CLOCK_REALTIME'
    | 'CLOCK_THREAD_CPUTIME_ID'
    | 'CREAT'
    | 'Chain'
    | 'Class'
    | 'Comparable'
    | 'Complex'
    | 'Constants'
    | 'DIG'
    | 'DIRECT'
    | 'DSYNC'
    | 'Data'
    | 'Dir'
    | 'DomainError'
    | 'E'
    | 'E2BIG'
    | 'EACCES'
    | 'EADDRINUSE'
    | 'EADDRNOTAVAIL'
    | 'EADV'
    | 'EAFNOSUPPORT'
    | 'EAGAIN'
    | 'EALREADY'
    | 'EAUTH'
    | 'EBADARCH'
    | 'EBADE'
    | 'EBADEXEC'
    | 'EBADF'
    | 'EBADFD'
    | 'EBADMACHO'
    | 'EBADMSG'
    | 'EBADR'
    | 'EBADRPC'
    | 'EBADRQC'
    | 'EBADSLT'
    | 'EBFONT'
    | 'EBUSY'
    | 'ECANCELED'
    | 'ECAPMODE'
    | 'ECHILD'
    | 'ECHRNG'
    | 'ECOMM'
    | 'ECONNABORTED'
    | 'ECONNREFUSED'
    | 'ECONNRESET'
    | 'EDEADLK'
    | 'EDEADLOCK'
    | 'EDESTADDRREQ'
    | 'EDEVERR'
    | 'EDOM'
    | 'EDOOFUS'
    | 'EDOTDOT'
    | 'EDQUOT'
    | 'EEXIST'
    | 'EFAULT'
    | 'EFBIG'
    | 'EFTYPE'
    | 'EHOSTDOWN'
    | 'EHOSTUNREACH'
    | 'EIDRM'
    | 'EILSEQ'
    | 'EINPROGRESS'
    | 'EINTEGRITY'
    | 'EINTR'
    | 'EINVAL'
    | 'EIO'
    | 'EIPSEC'
    | 'EISCONN'
    | 'EISDIR'
    | 'EISNAM'
    | 'EKEYEXPIRED'
    | 'EKEYREJECTED'
    | 'EKEYREVOKED'
    | 'EL2HLT'
    | 'EL2NSYNC'
    | 'EL3HLT'
    | 'EL3RST'
    | 'ELIBACC'
    | 'ELIBBAD'
    | 'ELIBEXEC'
    | 'ELIBMAX'
    | 'ELIBSCN'
    | 'ELNRNG'
    | 'ELOOP'
    | 'EMEDIUMTYPE'
    | 'EMFILE'
    | 'EMLINK'
    | 'EMSGSIZE'
    | 'EMULTIHOP'
    | 'ENAMETOOLONG'
    | 'ENAVAIL'
    | 'ENEEDAUTH'
    | 'ENETDOWN'
    | 'ENETRESET'
    | 'ENETUNREACH'
    | 'ENFILE'
    | 'ENOANO'
    | 'ENOATTR'
    | 'ENOBUFS'
    | 'ENOCSI'
    | 'ENODATA'
    | 'ENODEV'
    | 'ENOENT'
    | 'ENOEXEC'
    | 'ENOKEY'
    | 'ENOLCK'
    | 'ENOLINK'
    | 'ENOMEDIUM'
    | 'ENOMEM'
    | 'ENOMSG'
    | 'ENONET'
    | 'ENOPKG'
    | 'ENOPOLICY'
    | 'ENOPROTOOPT'
    | 'ENOSPC'
    | 'ENOSR'
    | 'ENOSTR'
    | 'ENOSYS'
    | 'ENOTBLK'
    | 'ENOTCAPABLE'
    | 'ENOTCONN'
    | 'ENOTDIR'
    | 'ENOTEMPTY'
    | 'ENOTNAM'
    | 'ENOTRECOVERABLE'
    | 'ENOTSOCK'
    | 'ENOTSUP'
    | 'ENOTTY'
    | 'ENOTUNIQ'
    | 'ENV'
    | 'ENXIO'
    | 'EOFError'
    | 'EOPNOTSUPP'
    | 'EOVERFLOW'
    | 'EOWNERDEAD'
    | 'EPERM'
    | 'EPFNOSUPPORT'
    | 'EPIPE'
    | 'EPROCLIM'
    | 'EPROCUNAVAIL'
    | 'EPROGMISMATCH'
    | 'EPROGUNAVAIL'
    | 'EPROTO'
    | 'EPROTONOSUPPORT'
    | 'EPROTOTYPE'
    | 'EPSILON'
    | 'EPWROFF'
    | 'EQFULL'
    | 'ERANGE'
    | 'EREMCHG'
    | 'EREMOTE'
    | 'EREMOTEIO'
    | 'ERESTART'
    | 'ERFKILL'
    | 'EROFS'
    | 'ERPCMISMATCH'
    | 'ESHLIBVERS'
    | 'ESHUTDOWN'
    | 'ESOCKTNOSUPPORT'
    | 'ESPIPE'
    | 'ESRCH'
    | 'ESRMNT'
    | 'ESTALE'
    | 'ESTRPIPE'
    | 'ETIME'
    | 'ETIMEDOUT'
    | 'ETOOMANYREFS'
    | 'ETXTBSY'
    | 'EUCLEAN'
    | 'EUNATCH'
    | 'EUSERS'
    | 'EWOULDBLOCK'
    | 'EXCL'
    | 'EXDEV'
    | 'EXFULL'
    | 'EXTENDED'
    | 'Enumerable'
    | 'Enumerator'
    | 'Errno'
    | 'Exception'
    | 'FNM_CASEFOLD'
    | 'FNM_DOTMATCH'
    | 'FNM_NOESCAPE'
    | 'FNM_PATHNAME'
    | 'FNM_SYSCASE'
    | 'FalseClass'
    | 'Fiber'
    | 'FiberError'
    | 'File'
    | 'FileTest'
    | 'Fixnum'
    | 'Float'
    | 'FloatDomainError'
    | 'FrozenError'
    | 'GC'
    | 'Generator'
    | 'Hash'
    | 'IGNORECASE'
    | 'INFINITY'
    | 'IO'
    | 'IOError'
    | 'IPPROTO_AH'
    | 'IPPROTO_DSTOPTS'
    | 'IPPROTO_ESP'
    | 'IPPROTO_FRAGMENT'
    | 'IPPROTO_ICMP'
    | 'IPPROTO_ICMPV6'
    | 'IPPROTO_IP'
    | 'IPPROTO_IPV6'
    | 'IPPROTO_NONE'
    | 'IPPROTO_RAW'
    | 'IPPROTO_ROUTING'
    | 'IPPROTO_TCP'
    | 'IPPROTO_UDP'
    | 'IPSocket'
    | 'IPV6_JOIN_GROUP'
    | 'IPV6_LEAVE_GROUP'
    | 'IPV6_MULTICAST_HOPS'
    | 'IPV6_MULTICAST_IF'
    | 'IPV6_MULTICAST_LOOP'
    | 'IPV6_UNICAST_HOPS'
    | 'IPV6_V6ONLY'
    | 'IP_ADD_MEMBERSHIP'
    | 'IP_ADD_SOURCE_MEMBERSHIP'
    | 'IP_BLOCK_SOURCE'
    | 'IP_DROP_MEMBERSHIP'
    | 'IP_DROP_SOURCE_MEMBERSHIP'
    | 'IP_HDRINCL'
    | 'IP_IPSEC_POLICY'
    | 'IP_MSFILTER'
    | 'IP_MULTICAST_IF'
    | 'IP_MULTICAST_LOOP'
    | 'IP_MULTICAST_TTL'
    | 'IP_OPTIONS'
    | 'IP_PKTINFO'
    | 'IP_RECVDSTADDR'
    | 'IP_RECVOPTS'
    | 'IP_RECVRETOPTS'
    | 'IP_RECVTOS'
    | 'IP_RECVTTL'
    | 'IP_RETOPTS'
    | 'IP_TOS'
    | 'IP_TTL'
    | 'IP_UNBLOCK_SOURCE'
    | 'IndexError'
    | 'Integer'
    | 'Kernel'
    | 'KeyError'
    | 'LOCK_EX'
    | 'LOCK_NB'
    | 'LOCK_SH'
    | 'LOCK_UN'
    | 'Lazy'
    | 'LocalJumpError'
    | 'MANT_DIG'
    | 'MAX'
    | 'MAX_10_EXP'
    | 'MAX_EXP'
    | 'MCAST_BLOCK_SOURCE'
    | 'MCAST_JOIN_GROUP'
    | 'MCAST_JOIN_SOURCE_GROUP'
    | 'MCAST_LEAVE_GROUP'
    | 'MCAST_LEAVE_SOURCE_GROUP'
    | 'MCAST_UNBLOCK_SOURCE'
    | 'MIN'
    | 'MIN_10_EXP'
    | 'MIN_EXP'
    | 'MRUBY_COPYRIGHT'
    | 'MRUBY_DESCRIPTION'
    | 'MRUBY_PLATFORM'
    | 'MRUBY_RELEASE_DATE'
    | 'MRUBY_RELEASE_NO'
    | 'MRUBY_REVISION'
    | 'MRUBY_VERSION'
    | 'MSG_CTRUNC'
    | 'MSG_DONTROUTE'
    | 'MSG_DONTWAIT'
    | 'MSG_EOR'
    | 'MSG_NOSIGNAL'
    | 'MSG_OOB'
    | 'MSG_PEEK'
    | 'MSG_TRUNC'
    | 'MSG_WAITALL'
    | 'MULTILINE'
    | 'MatchData'
    | 'Math'
    | 'Method'
    | 'Module'
    | 'NAN'
    | 'NI_DGRAM'
    | 'NI_MAXHOST'
    | 'NI_MAXSERV'
    | 'NI_NAMEREQD'
    | 'NI_NOFQDN'
    | 'NI_NUMERICHOST'
    | 'NI_NUMERICSERV'
    | 'NOATIME'
    | 'NOCTTY'
    | 'NOERROR'
    | 'NOFOLLOW'
    | 'NONBLOCK'
    | 'NONE'
    | 'NULL'
    | 'NameError'
    | 'NilClass'
    | 'NoMatchingPatternError'
    | 'NoMemoryError'
    | 'NoMethodError'
    | 'NotImplementedError'
    | 'Numeric'
    | 'Object'
    | 'ObjectSpace'
    | 'Option'
    | 'PARSE_DEPTH_LIMIT'
    | 'PATH_SEPARATOR'
    | 'PF_INET'
    | 'PF_INET6'
    | 'PF_LINK'
    | 'PF_LOCAL'
    | 'PF_ROUTE'
    | 'PF_UNIX'
    | 'PF_UNSPEC'
    | 'PI'
    | 'Proc'
    | 'Process'
    | 'RADIX'
    | 'RDONLY'
    | 'RDWR'
    | 'RSYNC'
    | 'RUBY_ENGINE'
    | 'RUBY_ENGINE_VERSION'
    | 'RUBY_VERSION'
    | 'Random'
    | 'Range'
    | 'RangeError'
    | 'Rational'
    | 'Regexp'
    | 'RegexpError'
    | 'RuntimeError'
    | 'SEEK_CUR'
    | 'SEEK_END'
    | 'SEEK_SET'
    | 'SEPARATOR'
    | 'SHARE_DELETE'
    | 'SHUT_RD'
    | 'SHUT_RDWR'
    | 'SHUT_WR'
    | 'SOCK_DGRAM'
    | 'SOCK_RAW'
    | 'SOCK_SEQPACKET'
    | 'SOCK_STREAM'
    | 'SOL_SOCKET'
    | 'SO_BROADCAST'
    | 'SO_DEBUG'
    | 'SO_DONTROUTE'
    | 'SO_ERROR'
    | 'SO_KEEPALIVE'
    | 'SO_LINGER'
    | 'SO_NOSIGPIPE'
    | 'SO_OOBINLINE'
    | 'SO_RCVBUF'
    | 'SO_RCVLOWAT'
    | 'SO_RCVTIMEO'
    | 'SO_REUSEADDR'
    | 'SO_REUSEPORT'
    | 'SO_SNDBUF'
    | 'SO_SNDLOWAT'
    | 'SO_SNDTIMEO'
    | 'SO_TIMESTAMP'
    | 'SO_TYPE'
    | 'STACK_LIMIT'
    | 'STDERR'
    | 'STDIN'
    | 'STDOUT'
    | 'STEP_LIMIT'
    | 'SYNC'
    | 'ScriptError'
    | 'Set'
    | 'Signal'
    | 'Socket'
    | 'SocketError'
    | 'StandardError'
    | 'Status'
    | 'StopIteration'
    | 'String'
    | 'Struct'
    | 'Symbol'
    | 'SyntaxError'
    | 'SystemCallError'
    | 'SystemStackError'
    | 'TCPServer'
    | 'TCPSocket'
    | 'TCP_CONNECTION_INFO'
    | 'TCP_KEEPALIVE'
    | 'TCP_KEEPCNT'
    | 'TCP_KEEPINTVL'
    | 'TCP_MAXSEG'
    | 'TCP_NODELAY'
    | 'TMPFILE'
    | 'TRUNC'
    | 'Time'
    | 'Tms'
    | 'TrueClass'
    | 'TypeError'
    | 'UDPSocket'
    | 'UNIXServer'
    | 'UNIXSocket'
    | 'UnboundMethod'
    | 'UncaughtThrowError'
    | 'WNOHANG'
    | 'WRONLY'
    | 'WUNTRACED'
    | 'Yielder'
    | 'ZeroDivisionError'
    ;

IDENTIFIER
    : NonNumberedLocalIdentifier
    | '__byteindex'
    | '__byterindex'
    | '__callee__'
    | '__case_eqq'
    | '__chars'
    | '__clear'
    | '__cmp'
    | '__codepoints'
    | '__coerce_step_counter'
    | '__combination'
    | '__combination_init'
    | '__combination_next'
    | '__compact'
    | '__count'
    | '__delete'
    | '__difference'
    | '__do_with_enum'
    | '__ensure'
    | '__errno_define'
    | '__errno_list'
    | '__except'
    | '__fetch'
    | '__fill_exec'
    | '__fill_parse_arg'
    | '__group'
    | '__id__'
    | '__index'
    | '__init'
    | '__intersection'
    | '__last_group'
    | '__lines'
    | '__max'
    | '__merge'
    | '__method__'
    | '__min'
    | '__minmax'
    | '__normalize_index'
    | '__num_to_a'
    | '__partition'
    | '__pat_values'
    | '__post_match'
    | '__pre_match'
    | '__product_generate'
    | '__product_next'
    | '__rindex'
    | '__rpartition'
    | '__scrub'
    | '__scrub_chunks'
    | '__send__'
    | '__slice_bang'
    | '__split'
    | '__sub_replace'
    | '__subtract'
    | '__svalue'
    | '__svalue_eq'
    | '__to_h'
    | '__union'
    | '__uniq'
    | '__update_hash'
    | '__upto_endless'
    | '__value_eq'
    | '__values'
    | '__xor'
    | '_accept'
    | '_accept2'
    | '_allocate'
    | '_atime'
    | '_bind'
    | '_chdir'
    | '_connect'
    | '_ctime'
    | '_listen'
    | '_mtime'
    | '_pipe'
    | '_popen'
    | '_recvfrom'
    | '_setnonblock'
    | '_sockaddr_family'
    | '_sockaddr_in'
    | '_socket'
    | '_sys_fail'
    | '_sysclose'
    | '_to_array'
    | 'abs'
    | 'abs2'
    | 'absolute_path'
    | 'accept'
    | 'accept_nonblock'
    | 'acos'
    | 'acosh'
    | 'add'
    | 'add_all'
    | 'addr'
    | 'afamily'
    | 'alias_method'
    | 'allocate'
    | 'ancestors'
    | 'angle'
    | 'append'
    | 'append_as_bytes'
    | 'arg'
    | 'args'
    | 'arity'
    | 'asctime'
    | 'asin'
    | 'asinh'
    | 'assoc'
    | 'at'
    | 'atan'
    | 'atan2'
    | 'atanh'
    | 'atime'
    | 'attached_object'
    | 'attr'
    | 'attr_accessor'
    | 'attr_reader'
    | 'attr_writer'
    | 'b'
    | 'backtrace'
    | 'basename'
    | 'bind'
    | 'bind_call'
    | 'binding'
    | 'bit_length'
    | 'bool'
    | 'bsearch'
    | 'bsearch_index'
    | 'byteindex'
    | 'byterindex'
    | 'bytes'
    | 'bytesize'
    | 'byteslice'
    | 'bytesplice'
    | 'call'
    | 'caller'
    | 'capitalize'
    | 'captures'
    | 'casecmp'
    | 'catch'
    | 'cbrt'
    | 'ceil'
    | 'ceildiv'
    | 'center'
    | 'chain'
    | 'chars'
    | 'chdir'
    | 'children'
    | 'chmod'
    | 'chomp'
    | 'chop'
    | 'chr'
    | 'chroot'
    | 'chunk'
    | 'chunk_while'
    | 'clamp'
    | 'class_eval'
    | 'class_exec'
    | 'class_variable_get'
    | 'class_variable_set'
    | 'class_variables'
    | 'classify'
    | 'clear'
    | 'clock_getres'
    | 'clock_gettime'
    | 'clone'
    | 'close'
    | 'close_write'
    | 'codepoints'
    | 'collect'
    | 'collect_concat'
    | 'combination'
    | 'compact'
    | 'compile'
    | 'concat'
    | 'conj'
    | 'conjugate'
    | 'connect'
    | 'connect_nonblock'
    | 'const_get'
    | 'const_missing'
    | 'const_set'
    | 'constants'
    | 'cos'
    | 'cosh'
    | 'count'
    | 'count_objects'
    | 'cstime'
    | 'ctime'
    | 'current'
    | 'curry'
    | 'cutime'
    | 'cycle'
    | 'data'
    | 'day'
    | 'deconstruct'
    | 'deconstruct_keys'
    | 'default'
    | 'default_proc'
    | 'define'
    | 'define_method'
    | 'define_singleton_method'
    | 'delete'
    | 'delete_all'
    | 'delete_at'
    | 'delete_if'
    | 'delete_prefix'
    | 'delete_suffix'
    | 'denominator'
    | 'detect'
    | 'difference'
    | 'dig'
    | 'digits'
    | 'dirname'
    | 'disable'
    | 'div'
    | 'divide'
    | 'divmod'
    | 'do_not_reverse_lookup'
    | 'downcase'
    | 'downto'
    | 'drop'
    | 'drop_while'
    | 'dump'
    | 'dup'
    | 'each'
    | 'each_byte'
    | 'each_char'
    | 'each_child'
    | 'each_codepoint'
    | 'each_cons'
    | 'each_entry'
    | 'each_index'
    | 'each_key'
    | 'each_line'
    | 'each_object'
    | 'each_pair'
    | 'each_slice'
    | 'each_value'
    | 'each_with_index'
    | 'each_with_object'
    | 'enable'
    | 'entries'
    | 'enum_for'
    | 'eof'
    | 'erf'
    | 'erfc'
    | 'errno'
    | 'escape'
    | 'eval'
    | 'except'
    | 'exception'
    | 'exitstatus'
    | 'exp'
    | 'expand_path'
    | 'expm1'
    | 'extend'
    | 'extname'
    | 'fail'
    | 'family'
    | 'fdiv'
    | 'feed'
    | 'fetch'
    | 'fetch_values'
    | 'fileno'
    | 'fill'
    | 'filter'
    | 'filter_map'
    | 'find'
    | 'find_all'
    | 'find_index'
    | 'first'
    | 'flat_map'
    | 'flatten'
    | 'flock'
    | 'floor'
    | 'flush'
    | 'for_fd'
    | 'force'
    | 'foreach'
    | 'format'
    | 'freeze'
    | 'frexp'
    | 'gcd'
    | 'generational_mode'
    | 'getaddress'
    | 'getaddrinfo'
    | 'getbyte'
    | 'getc'
    | 'getgm'
    | 'gethostname'
    | 'getlocal'
    | 'getnameinfo'
    | 'getpeereid'
    | 'getpeername'
    | 'gets'
    | 'getsockname'
    | 'getsockopt'
    | 'getutc'
    | 'getwd'
    | 'global_variables'
    | 'gm'
    | 'gmt_offset'
    | 'gmtime'
    | 'gmtoff'
    | 'grep'
    | 'grep_v'
    | 'group_by'
    | 'gsub'
    | 'hash'
    | 'hex'
    | 'hour'
    | 'hypot'
    | 'i'
    | 'imag'
    | 'imaginary'
    | 'include'
    | 'included_modules'
    | 'index'
    | 'initialize'
    | 'inject'
    | 'insert'
    | 'inspect'
    | 'inspect_sockaddr'
    | 'instance_eval'
    | 'instance_exec'
    | 'instance_method'
    | 'instance_methods'
    | 'instance_variable_get'
    | 'instance_variable_set'
    | 'instance_variables'
    | 'int'
    | 'intern'
    | 'intersection'
    | 'interval_ratio'
    | 'invert'
    | 'ip'
    | 'ip_address'
    | 'ip_address_list'
    | 'ip_port'
    | 'ip_unpack'
    | 'isatty'
    | 'itself'
    | 'join'
    | 'keep_if'
    | 'key'
    | 'keys'
    | 'kill'
    | 'lambda'
    | 'last'
    | 'last_match'
    | 'lazy'
    | 'lcm'
    | 'ldexp'
    | 'length'
    | 'level'
    | 'lines'
    | 'linger'
    | 'list'
    | 'listen'
    | 'ljust'
    | 'local'
    | 'local_address'
    | 'local_variable_get'
    | 'local_variable_set'
    | 'local_variables'
    | 'localtime'
    | 'log'
    | 'log10'
    | 'log1p'
    | 'log2'
    | 'loop'
    | 'lstrip'
    | 'magnitude'
    | 'malloc_threshold'
    | 'map'
    | 'match'
    | 'max'
    | 'max_by'
    | 'mday'
    | 'members'
    | 'merge'
    | 'message'
    | 'method'
    | 'method_removed'
    | 'methods'
    | 'min'
    | 'min_by'
    | 'minmax'
    | 'minmax_by'
    | 'mkdir'
    | 'mktime'
    | 'module_eval'
    | 'module_exec'
    | 'modulo'
    | 'mon'
    | 'month'
    | 'mtime'
    | 'name'
    | 'named_captures'
    | 'names'
    | 'nesting'
    | 'new'
    | 'next_values'
    | 'now'
    | 'nsec'
    | 'ntop'
    | 'numerator'
    | 'object_id'
    | 'oct'
    | 'offset'
    | 'open'
    | 'options'
    | 'optname'
    | 'ord'
    | 'owner'
    | 'p'
    | 'pack'
    | 'pack_sockaddr_in'
    | 'pack_sockaddr_un'
    | 'pair'
    | 'parameters'
    | 'partition'
    | 'path'
    | 'peek'
    | 'peek_values'
    | 'peeraddr'
    | 'permutation'
    | 'pfamily'
    | 'phase'
    | 'pid'
    | 'pipe'
    | 'polar'
    | 'pop'
    | 'popen'
    | 'pos'
    | 'post_match'
    | 'pow'
    | 'ppid'
    | 'pre_match'
    | 'pread'
    | 'prepend'
    | 'print'
    | 'printf'
    | 'private'
    | 'private_instance_methods'
    | 'private_methods'
    | 'proc'
    | 'produce'
    | 'product'
    | 'protected'
    | 'protected_instance_methods'
    | 'protected_methods'
    | 'protocol'
    | 'pton'
    | 'public'
    | 'public_instance_methods'
    | 'public_methods'
    | 'public_send'
    | 'push'
    | 'putc'
    | 'puts'
    | 'pwd'
    | 'pwrite'
    | 'quo'
    | 'quote'
    | 'raise'
    | 'rand'
    | 'rassoc'
    | 'read'
    | 'readbyte'
    | 'readchar'
    | 'readline'
    | 'readlines'
    | 'readlink'
    | 'real'
    | 'realpath'
    | 'receiver'
    | 'rect'
    | 'rectangular'
    | 'recv'
    | 'recv_nonblock'
    | 'recvfrom'
    | 'recvfrom_nonblock'
    | 'reduce'
    | 'regexp'
    | 'rehash'
    | 'reject'
    | 'remainder'
    | 'remote_address'
    | 'remove_class_variable'
    | 'remove_instance_variable'
    | 'remove_method'
    | 'rename'
    | 'repeated_combination'
    | 'repeated_permutation'
    | 'replace'
    | 'reset'
    | 'result'
    | 'resume'
    | 'reverse'
    | 'reverse_each'
    | 'rewind'
    | 'rfind'
    | 'rindex'
    | 'rjust'
    | 'rmdir'
    | 'rotate'
    | 'round'
    | 'rpartition'
    | 'rstrip'
    | 'sample'
    | 'scan'
    | 'scrub'
    | 'sec'
    | 'seek'
    | 'select'
    | 'send'
    | 'set_backtrace'
    | 'setbyte'
    | 'setsockopt'
    | 'shift'
    | 'shuffle'
    | 'shutdown'
    | 'signame'
    | 'sin'
    | 'singleton_class'
    | 'singleton_method'
    | 'singleton_methods'
    | 'sinh'
    | 'size'
    | 'slice'
    | 'sockaddr_in'
    | 'sockaddr_un'
    | 'socketpair'
    | 'socktype'
    | 'sort'
    | 'sort_by'
    | 'source'
    | 'source_location'
    | 'split'
    | 'sprintf'
    | 'sqrt'
    | 'squeeze'
    | 'srand'
    | 'start'
    | 'stat'
    | 'step'
    | 'step_limit'
    | 'step_ratio'
    | 'stime'
    | 'stopsig'
    | 'store'
    | 'string'
    | 'strip'
    | 'sub'
    | 'subclasses'
    | 'subtract'
    | 'succ'
    | 'sum'
    | 'super_method'
    | 'superclass'
    | 'swapcase'
    | 'symlink'
    | 'sync'
    | 'sysaccept'
    | 'sysopen'
    | 'sysread'
    | 'sysseek'
    | 'syswrite'
    | 'tag'
    | 'take'
    | 'take_while'
    | 'tally'
    | 'tan'
    | 'tanh'
    | 'tap'
    | 'tap_each'
    | 'tcp'
    | 'tell'
    | 'termsig'
    | 'throw'
    | 'times'
    | 'to_a'
    | 'to_c'
    | 'to_enum'
    | 'to_f'
    | 'to_h'
    | 'to_hash'
    | 'to_i'
    | 'to_int'
    | 'to_proc'
    | 'to_r'
    | 'to_s'
    | 'to_sockaddr'
    | 'to_str'
    | 'to_sym'
    | 'tr'
    | 'tr_s'
    | 'transfer'
    | 'transform_keys'
    | 'transform_values'
    | 'transpose'
    | 'truncate'
    | 'tv_nsec'
    | 'udp'
    | 'umask'
    | 'unbind'
    | 'undef_method'
    | 'undefined_instance_methods'
    | 'ungetbyte'
    | 'ungetc'
    | 'union'
    | 'uniq'
    | 'unix'
    | 'unix_path'
    | 'unlink'
    | 'unpack'
    | 'unpack1'
    | 'unpack_sockaddr_in'
    | 'unpack_sockaddr_un'
    | 'unshift'
    | 'upcase'
    | 'update'
    | 'upto'
    | 'usec'
    | 'utc'
    | 'utc_offset'
    | 'utime'
    | 'value'
    | 'values'
    | 'values_at'
    | 'wait'
    | 'wait2'
    | 'waitpid'
    | 'waitpid2'
    | 'wday'
    | 'with'
    | 'with_index'
    | 'with_object'
    | 'write'
    | 'yday'
    | 'year'
    | 'yield_self'
    | 'zip'
    | 'zone'
    ;

SEMICOLON
    : ';'
    ;

NL
    : ('\r'? '\n' [ \t\f]* ('#' ~[\r\n]* '\r'? '\n' [ \t\f]*)?)+
    ;

LINE_CONTINUATION
    : '\\' '\r'? '\n' -> skip
    ;

COMMENT
    : '#' ~[\r\n]* -> skip
    ;

BLOCK_COMMENT
    : '=begin' ( '\r'? '\n' | [ \t] ) .*? '\r'? '\n' '=end' ~[\r\n]* -> skip
    ;

WS
    : [ \t\f\r]+ -> skip
    ;

fragment DecimalDigits
    : [0-9] ('_'? [0-9])*
    ;

fragment NonNumberedLocalIdentifier
    : [a-z] [a-zA-Z_0-9]*
    | '_'
    | '_0'
    | '_' [a-zA-Z_] [a-zA-Z_0-9]*
    | '_' [0-9] [a-zA-Z_0-9]+
    ;

fragment NumericCore
    : DecimalDigits '.' DecimalDigits ExponentPart?
    | DecimalDigits ExponentPart
    | '0' [xX] HexDigits
    | '0' [bB] BinaryDigits
    | '0' [oO] OctalDigits
    | '0' [dD] DecimalDigits
    | DecimalDigits
    ;

fragment HexDigits
    : [0-9a-fA-F] ('_'? [0-9a-fA-F])*
    ;

fragment BinaryDigits
    : [01] ('_'? [01])*
    ;

fragment OctalDigits
    : [0-7] ('_'? [0-7])*
    ;

fragment ExponentPart
    : [eE] [+-]? DecimalDigits
    ;

fragment BackslashEscape
    : '\\' ~[xucCM]
    | '\\x' [0-9a-fA-F] [0-9a-fA-F]?
    | '\\u' [0-9a-cA-Ce-fE-F] [0-9a-fA-F] [0-9a-fA-F] [0-9a-fA-F]
    | '\\ud' [0-7] [0-9a-fA-F] [0-9a-fA-F]
    | '\\u{' UnicodeCodepoint (' ' UnicodeCodepoint)* '}'
    | '\\cA'
    | '\\C-A'
    | '\\M-' ~[\\]
    ;

fragment SingleQuotedCharacter
    : '\\' .
    | ~['\\]
    ;

fragment UnicodeCodepoint
    : [0-9a-cA-Ce-fE-F] [0-9a-fA-F]? [0-9a-fA-F]? [0-9a-fA-F]?
    | [dD] [0-7] [0-9a-fA-F] [0-9a-fA-F]
    | [1-9a-fA-F] [0-9a-fA-F] [0-9a-fA-F] [0-9a-fA-F] [0-9a-fA-F]
    | '10' [0-9a-fA-F] [0-9a-fA-F] [0-9a-fA-F] [0-9a-fA-F]
    ;

fragment SimpleInterpolation
    : '#{' InterpolationCharacter* '}'
    | '#@@' [a-zA-Z_] [a-zA-Z_0-9]*
    | '#@' [a-zA-Z_] [a-zA-Z_0-9]*
    | '#$' [a-zA-Z_] [a-zA-Z_0-9]*
    ;

fragment InterpolationCharacter
    : BackslashEscape
    | '\'' SingleQuotedCharacter* '\''
    | '"' InterpolationStringCharacter* '"'
    | '{' InterpolationBraceCharacter* '}'
    | ~[{}'"\\]
    ;

fragment InterpolationStringCharacter
    : BackslashEscape
    | '#{' InterpolationBraceCharacter* '}'
    | ~["\\]
    ;

fragment InterpolationBraceCharacter
    : BackslashEscape
    | '\'' SingleQuotedCharacter* '\''
    | '"' NestedInterpolationStringCharacter* '"'
    | '{' InterpolationBraceCharacter* '}'
    | ~[{}'"\\]
    ;

fragment NestedInterpolationStringCharacter
    : BackslashEscape
    | '#{' NestedInterpolationCharacter* '}'
    | ~["\\]
    ;

fragment NestedInterpolationCharacter
    : BackslashEscape
    | '\'' SingleQuotedCharacter* '\''
    | '"' DoubleQuotedCharacter* '"'
    | ~[{}'"\\]
    ;

fragment DoubleQuotedCharacter
    : BackslashEscape
    | '#' ~[{@$"\\]
    | ~["\\#]
    ;

fragment InterpolatedDoubleQuotedCharacter
    : BackslashEscape
    | SimpleInterpolation
    | ~["\\]
    ;

fragment InterpolatedCommandCharacter
    : BackslashEscape
    | SimpleInterpolation
    | ~[`\\]
    ;

fragment InterpolatedRegexpCharacter
    : '\\' .
    | SimpleInterpolation
    | ~[/\\]
    ;

fragment ParenthesizedPercentCharacter
    : BackslashEscape
    | '(' ParenthesizedPercentCharacter* ')'
    | ~[()\\]
    ;

fragment BracketedPercentCharacter
    : BackslashEscape
    | '[' BracketedPercentCharacter* ']'
    | ~[\][\\]
    ;

fragment BracedPercentCharacter
    : BackslashEscape
    | '{' BracedPercentCharacter* '}'
    | ~[{}\\]
    ;

fragment AngledPercentCharacter
    : BackslashEscape
    | '<' AngledPercentCharacter* '>'
    | ~[<>\\]
    ;

fragment SlashPercentCharacter
    : BackslashEscape
    | ~[/\\]
    ;

fragment InterpolatedSlashPercentCharacter
    : BackslashEscape
    | SimpleInterpolation
    | ~[/\\]
    ;

fragment BangPercentCharacter
    : BackslashEscape
    | ~[!\\]
    ;

fragment InterpolatedParenthesizedPercentCharacter
    : BackslashEscape
    | SimpleInterpolation
    | '(' InterpolatedParenthesizedPercentCharacter* ')'
    | ~[()\\]
    ;

fragment InterpolatedBracketedPercentCharacter
    : BackslashEscape
    | SimpleInterpolation
    | '[' InterpolatedBracketedPercentCharacter* ']'
    | ~[\][\\]
    ;

fragment InterpolatedBracedPercentCharacter
    : BackslashEscape
    | SimpleInterpolation
    | '{' InterpolatedBracedPercentCharacter* '}'
    | ~[{}\\]
    ;

fragment InterpolatedAngledPercentCharacter
    : BackslashEscape
    | SimpleInterpolation
    | '<' InterpolatedAngledPercentCharacter* '>'
    | ~[<>\\]
    ;

fragment InterpolatedBangPercentCharacter
    : BackslashEscape
    | SimpleInterpolation
    | ~[!\\]
    ;
