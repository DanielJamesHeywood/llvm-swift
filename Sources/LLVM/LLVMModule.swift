import SystemPackage

import LLVMC

public final class LLVMModule {
    
    @usableFromInline
    internal let _rawModule: LLVMModuleRef
    
    public let context: LLVMContext
    
    @inlinable
    public init(id: String = "", triple: String? = nil, dataLayout: LLVMDataLayout? = nil, in context: LLVMContext) {
        precondition(!id.contains("\0"), "Unexpected character \"\\0\" in \(id.debugDescription)")
        self._rawModule = LLVMModuleCreateWithNameInContext(id, context._rawContext)
        self.context = context
        if let triple {
            precondition(!triple.contains("\0"), "Unexpected character \"\\0\" in \(triple.debugDescription)")
            LLVMSetTarget(_rawModule, triple)
        }
        if let dataLayout {
            LLVMSetModuleDataLayout(_rawModule, dataLayout._rawDataLayout)
        }
    }
    
    @inlinable
    deinit {
        LLVMDisposeModule(_rawModule)
    }
    
    @inlinable
    public func addFunction(
        _ name: String = "",
        type: LLVMFunctionType,
        linkage: LLVMLinkage = .external
    ) -> LLVMFunction {
        precondition(!name.contains("\0"), "Unexpected character \"\\0\" in \(name.debugDescription)")
        precondition(type.context == context, "The type is not in the same context as the module")
        let rawValue = LLVMAddFunction(_rawModule, name, type._rawType) as LLVMValueRef
        if linkage != .external {
            LLVMSetLinkage(rawValue, linkage._rawLinkage)
        }
        return LLVMFunction(_rawValue: rawValue, in: self)
    }
    
    @inlinable
    public func addGlobal(
        _ name: String = "",
        type: LLVMType,
        linkage: LLVMLinkage = .external,
        initializer: LLVMConstant? = nil
    ) -> LLVMGlobalVariable {
        precondition(!name.contains("\0"), "Unexpected character \"\\0\" in \(name.debugDescription)")
        precondition(type.context == context, "The type is not in the same context as the module")
        let rawValue = LLVMAddGlobal(_rawModule, type._rawType, name) as LLVMValueRef
        if linkage != .external {
            LLVMSetLinkage(rawValue, linkage._rawLinkage)
        }
        if let initializer {
            precondition(initializer.context == context, "The initializer is not in the same context as the module")
            LLVMSetInitializer(rawValue, initializer._rawValue)
        }
        return LLVMGlobalVariable(_rawValue: rawValue, in: self)
    }
    
    @inlinable
    public func writeIR(to path: FilePath) throws(LLVMError) {
        var rawMessage = nil as UnsafeMutablePointer<CChar>?
        guard LLVMPrintModuleToFile(_rawModule, path.string, &rawMessage) == 0 else {
            defer {
                LLVMDisposeMessage(rawMessage)
            }
            throw LLVMError(_rawMessage: rawMessage!)
        }
    }
}

extension LLVMModule: Equatable {
    
    @inlinable
    public static func == (lhs: LLVMModule, rhs: LLVMModule) -> Bool { lhs._rawModule == rhs._rawModule }
}

extension LLVMModule: Hashable {
    
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(_rawModule)
    }
}

extension LLVMModule: CustomReflectable {
    
    @inlinable
    public var customMirror: Mirror { Mirror(self, children: [:], displayStyle: .class) }
}
