// Public types preserved from the TypeScript API.
import * as monaco from "monaco-editor-core";
import "./chat-lang";
export type EditorDidMount = (editor: monaco.editor.IStandaloneCodeEditor, m: typeof monaco) => monaco.IDisposable;
type EditorProps = {
    editorDidMount: EditorDidMount;
};
declare function Editor(props: EditorProps): import("react/jsx-runtime").JSX.Element;
declare const _default: import("react").MemoExoticComponent<typeof Editor>;
export default _default;
