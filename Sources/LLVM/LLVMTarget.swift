import LLVMC

public struct LLVMTarget: Hashable {
    
    @usableFromInline
    internal let _rawTarget: LLVMTargetRef
    
    @inlinable
    public init(from triple: String) throws(LLVMError) {
        precondition(!triple.contains("\0"), "Unexpected character \"\\0\" in \(triple.debugDescription)")
        var rawTarget = nil as LLVMTargetRef?
        var rawMessage = nil as UnsafeMutablePointer<CChar>?
        guard LLVMGetTargetFromTriple(triple, &rawTarget, &rawMessage) == 0 else {
            defer {
                LLVMDisposeMessage(rawMessage)
            }
            throw LLVMError(_rawMessage: rawMessage!)
        }
        self._rawTarget = rawTarget!
    }
}

extension LLVMTarget: CustomReflectable {
    
    @inlinable
    public var customMirror: Mirror { Mirror(self, children: [:]) }
}
