# RND-12 Label expressions

Milestone: M2 · Depends on: MDL-04, MDL-05, MDL-08 · Introduces: the expression language

## 1. Goal

An object on a view can carry a label expression, such as `${name}\n${property:Owner}`. The Java app then shows the result of that expression where it would show the name. This spec ports the language: given an object and an expression it returns the text, exactly as the Java app does. It is pure text work, with no drawing. RND-13 uses it for connection labels and EXP-01 for the labels of objects; TRE-02 uses it for the tree and CNV-12 builds the editor for it.

## 2. Click-through test

There is no window yet, and the result is text, so the owner compares text with the Java app.

1. In the Java app open `native/Reference/corpus/Archisurance.archimate`, open the view "Actor Cooperation view", select the business role "Customer" at the left and choose Properties → Label. Enter `${name} (${type})\n$model{name}`. The box shows "Customer (Business Role)" and under it "Archisurance". Do not save.
2. Run `swift test --package-path native/Packages/ArchimateKit --filter LabelExpressionTests`. It passes.
3. Open the test `rendersTheClickThroughExample` in `LabelExpressionTests`. It loads the same model, renders the same expression for the same element and expects the same two lines.
4. In the Java app try `${if:${property:None}:yes:no}`; the box shows "no". The test `rendersIfWithAnEmptyCondition` expects the same.

## 3. Data model

In `ArchimateRendering`:

- `LabelExpression`: two functions. `render(object, default)` returns the default when the object has no expression. `render(object, expression)` renders a given expression. A third returns the expression of the nearest ancestor folder that has one, for TRE-02.

The expression is stored in the feature `labelExpression` (MDL-05); nothing is added to the model. The objects and connections on a view that an expression walks over are MDL-08's, and the viewpoint's name is MDL-04's.

## 4. Java reference

Ported, under `com.archimatetool.editor/src/com/archimatetool/editor/ui/textrender/`: `TextRenderer.java`, `ITextRenderer.java`, `AbstractTextRenderer.java` and the ten renderers `NameRenderer`, `DocumentationRenderer`, `TypeRenderer`, `SpecializationRenderer`, `PropertiesRenderer`, `TextContentRenderer`, `RelationshipRenderer`, `ViewpointRenderer`, `IfRenderer`, `WordWrapRenderer`. Also `toText` in `com.archimatetool.markdown/src/com/archimatetool/markdown/MarkdownConverter.java`.

**Who has one** (`isSupportedObject`): ArchiMate objects and connections on a view, unless the concept is a junction; notes; groups; view references; plain connections; folders.

**Rendering**

1. No expression, or an empty one: the default text.
2. Every `\n` (backslash, n) becomes a line break.
3. The ten renderers run in the order above, each on the result of the one before. This repeats until a pass gives a text that was seen before, so an expression inside an expression is resolved from the inside out.
4. When ten different texts have been seen, the result is `*** Recursion Error in Label Expression ***`. Any error gives `*** Error in Label Expression ***`.
5. Last, `\:` becomes `:` and `\\` becomes `\`.

**Form.** `$prefix{expression}`; the prefix is optional. Prefixes: `model`, `view`, `mfolder`, `vfolder`, `source`, `target`, `parent`, and `<kind>:source` or `<kind>:target` with kind one of `connection`, `triggering`, `access`, `specialization`, `composition`, `assignment`, `aggregation`, `realization`, `serving`, `influence`, `flow`, `association`.

**Which object a prefix means** (`getObjectFromPrefix`). The "actual object" of an ArchiMate object or connection on a view is its concept, of a view reference the view it refers to, of anything else itself.

- No prefix: the actual object.
- `model`: the model. `view`: the view the object is on.
- `mfolder`: the folder that holds the actual object. `vfolder`: the folder that holds the view.
- `parent`: the actual object of what contains the object: the object it is nested in, or the view.
- `source`, `target`: for a connection, the actual object of that end.
- `<kind>:source`: the first connection arriving at the object whose actual object has a class name that contains the kind, in lower case; the result is the actual object of that connection's source. The kind `connection` so matches plain connections only. If no connection matches and the actual object is a concept: the first relationship in the model arriving at it whose class name contains the kind; the result is its source. `<kind>:target` is the mirror image, with leaving connections and relationships.
- A prefix that does not fit the object gives no object, and the expression becomes an empty text, except where noted below.

**Expressions**

- `{name}`: the name.
- `{documentation}` or `{doc}`: the documentation; for the model its purpose. Markdown is turned into plain text.
- `{type}`: the type's display name, such as "Business Actor" (`ArchiLabelProvider.getDefaultName`).
- `{specialization}`: the name of the primary specialization, or empty.
- `{property:KEY}`: the value of the first property with that key, or empty.
- `{properties}`: every property as `key: value`, one per line. `{propertiesvalues}`: every value, one per line. `{properties:SEP:KEY}`: the values of every property with that key, joined by SEP. These three are left as they are when the prefix gives no object with properties.
- `{content}`, with no prefix or with `connection:source` or `connection:target` only: the text of a note.
- `${strength}`: the strength of an influence relationship. `${accessType}`: "Write", "Read", "Access" or "Read/Write" for access types 0 to 3. No prefix; left as they are on any other object.
- `${viewpoint}`: the name of the viewpoint of the object's ArchiMate view, "None" when it has none; empty on other views.
- `${if:COND:THEN}` and `${if:COND:THEN:ELSE}`: THEN when COND is not blank, else ELSE or nothing. The form with ELSE is tried first. `${nvl:VALUE:ALT}`: VALUE when it is not blank, else ALT. A part cannot hold an unresolved expression, and a `:` in a part is written `\:`.
- `${wordwrap:N:TEXT}`: TEXT broken at spaces into lines of at most N characters (`WordWrapRenderer.wrap`, ported line for line).
- A key or a text to wrap ends at the first `}` and cannot start a new expression.

**Markdown to text** (`MarkdownConverter.toText`): a blank text stays as it is; headings, emphasis and links lose their marks; a link becomes its address; blocks are separated by an empty line; a list item keeps its `- `; an HTML block becomes nothing and inline HTML tags are dropped.

**Different on purpose**

- The Java app keeps a list of renderers that plug-ins can add to. Here it is a fixed list of ten.
- *Assumed:* Markdown is read with swift-markdown (Apple, Apache 2.0), the package the research names as the replacement for commonmark-java; APP-02 uses it too. It is the one third-party package this spec adds.
- *Assumed:* the display name of a type comes from the model types of MDL-01. If they have none, this spec adds the table of the 61 element names, the 11 relationship names and the names of the other types, taken from the `getDefaultName()` of the providers in `com.archimatetool.editor/src/com/archimatetool/editor/ui/factory/`.

## 5. UI on macOS

None: no screen. The editor for an expression is CNV-12.

## 6. Automation

None.

## 7. File compatibility

Reads the feature `labelExpression`; writes nothing. No model in the corpus has a label expression, and none is added: the result is text, which the reference pictures cannot check (D-12).

## 8. Localization

Six strings go in the package's String Catalog: the two error texts and the four access type names. "None" for the viewpoint comes from MDL-04. The type names come from MDL-01 or from the table above.

## 9. Tests

- L1 Unit: the 127 tests of `tests/com.archimatetool.editor.tests/src/com/archimatetool/editor/ui/textrender/` carried over to Swift Testing, class by class: `TextRendererTests` (23), `PropertiesRendererTests` (22), `IfRendererTests` (17), `TypeRendererTests` (15), `DocumentationRendererTests` (14), `NameRendererTests` (12), `AbstractTextRendererTests` (9), `SpecializationRendererTests` (6), `ViewpointRendererTests` (3), and `RelationshipRendererTests`, `TextContentRendererTests` and `WordWrapRendererTests` (2 each). The expected texts are copied unchanged.
- L1 Unit: the `toText` tests of `tests/com.archimatetool.markdown.tests/src/com/archimatetool/markdown/MarkdownConverterTests.java`: `toText_Blank`, `toText_Rendered`, `toText_LineBreaks`, `toText_Links`, `toText_HtmlRemoved`.
- L1 Unit: the two tests of the click-through.
- L2 Parity: none; see section 7.

## 10. Done when

Tested code is merged to `dev` and the click-through passes.
