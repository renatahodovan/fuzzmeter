
from antlr4 import *

relativeImport = False
if __name__ is not None and "." in __name__:
    relativeImport = True

class JavaScriptParserBase(Parser):
    @staticmethod
    def parser():
        if relativeImport:
            from .JavaScriptParser import JavaScriptParser
        else:
            from JavaScriptParser import JavaScriptParser
        return JavaScriptParser

    def p(self, s : str) -> bool:
        return self.prev(s)

    def prev(self, s : str) -> bool:
        return self._input.LT(-1).text == s

    def n(self, s : str) -> bool:
        return self.next(s)

    def next(self, s: str) -> bool:
        return self._input.LT(1).text == s

    def notLineTerminator(self) -> bool:
        JavaScriptParser = self.parser()

        return not self.here(JavaScriptParser.LineTerminator)

    def notLineTerminatorAfterNext(self) -> bool:
        """Returns {@code true} iff no line terminator (or a multi line comment with one) separates
        the next token from the token after it. It tells the await operator from the await identifier
        that ends the line."""
        JavaScriptParser = self.parser()

        index = self._input.LT(1).tokenIndex + 1
        end = self._input.LT(2).tokenIndex
        for i in range(index, end):
            token = self._input.get(i)
            if token.channel == Lexer.HIDDEN and (
                    token.type == JavaScriptParser.LineTerminator
                    or (token.type == JavaScriptParser.MultiLineComment and ('\r' in token.text or '\n' in token.text))):
                return False
        return True

    def notOpenBraceAndNotFunction(self) -> bool:
        JavaScriptParser = self.parser()

        nextTokenType = self._input.LT(1).type
        return nextTokenType != JavaScriptParser.OpenBrace and nextTokenType != JavaScriptParser.Function_

    def closeBrace(self) -> bool:
        JavaScriptParser = self.parser()

        return self._input.LT(1).type == JavaScriptParser.CloseBrace

    def notArrowFunctionBlock(self) -> bool:
        """Returns {@code true} unless the last token closes the block body of an arrow function. An
        arrow function is not the operand of an operator, a call or a member access, so the statement
        ends after its body: `x => {}` and `(y)` on the next line are two statements, not a call."""
        JavaScriptParser = self.parser()

        token = self._input.LT(-1)
        if token is None or token.type != JavaScriptParser.CloseBrace:
            return True
        depth = 0
        for index in range(token.tokenIndex, -1, -1):
            token = self._input.get(index)
            if token.channel != Token.DEFAULT_CHANNEL:
                continue
            if token.type == JavaScriptParser.CloseBrace:
                depth += 1
            elif token.type == JavaScriptParser.OpenBrace:
                depth -= 1
                if depth == 0:
                    previous = next((self._input.get(i) for i in range(index - 1, -1, -1)
                                     if self._input.get(i).channel == Token.DEFAULT_CHANNEL), None)
                    return previous is None or previous.type != JavaScriptParser.ARROW
        return True

    def here(self, tokenType: int) -> bool:
        """
        Returns {@code true} iff on the current index of the parser's
        token stream a token of the given {@code type} exists on the
        {@code HIDDEN} channel.
        :param:type:
                   the type of the token on the {@code HIDDEN} channel
                   to check.
        :return:{@code true} iff on the current index of the parser's
            token stream a token of the given {@code type} exists on the
            {@code HIDDEN} channel.
        """
        # Get the token ahead of the current index.
        assert isinstance(self.getCurrentToken(), Token)

        # Get the most recently emitted token.
        currentToken: Token = self._input.LT(-1)

        # Get the next token index.
        nextTokenIndex = 0 if currentToken is None else currentToken.tokenIndex + 1

        # Get the token after the `currentToken`. By using `_input.get(index)`,
        # we also grab a token that is (possibly) on the HIDDEN channel.
        nextToken: Token = self._input.get(nextTokenIndex)

        # Check if the token resides on the HIDDEN channel and if it's of the
        # provided type.
        return (nextToken.channel == Lexer.HIDDEN) and (nextToken.type == tokenType)

    def lineTerminatorAhead(self) -> bool:
        """
        Returns {@code true} iff on the current index of the parser's
        token stream a token exists on the {@code HIDDEN} channel which
        either is a line terminator, or is a multi line comment that
        contains a line terminator.

        :return: {@code true} iff on the current index of the parser's
        token stream a token exists on the {@code HIDDEN} channel which
        either is a line terminator, or is a multi line comment that
        contains a line terminator.
        """
        JavaScriptParser = self.parser()

        # Get the token ahead of the current index.
        possibleIndexEosToken: Token = self.getCurrentToken().tokenIndex - 1
        if (possibleIndexEosToken < 0):
            return False
        ahead: Token = self._input.get(possibleIndexEosToken)

        if ahead.channel != Lexer.HIDDEN:
            # We're only interested in tokens on the HIDDEN channel.
            return False

        if ahead.type == JavaScriptParser.LineTerminator:
            # There is definitely a line terminator ahead.
            return True

        if ahead.type == JavaScriptParser.WhiteSpaces:
            # Get the token ahead of the current whitespaces.
            possibleIndexEosToken = self.getCurrentToken().tokenIndex - 2
            if (possibleIndexEosToken < 0):
                return False
            ahead = self._input.get(possibleIndexEosToken)

        # Get the token's text and type.
        text = ahead.text
        tokenType = ahead.type

        # Check if the token is, or contains a line terminator.

        return (tokenType == JavaScriptParser.MultiLineComment and (("\r" in text) or ("\n" in text))) or \
            (tokenType == JavaScriptParser.LineTerminator)
