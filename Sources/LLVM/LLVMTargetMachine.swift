import LLVMC

public final class LLVMTargetMachine {
    
    @usableFromInline
    internal let _rawTargetMachine: LLVMTargetMachineRef
    
    @inlinable
    public init(target: LLVMTarget, triple: String) {
        precondition(!triple.contains("\0"), "Unexpected character \"\\0\" in \(triple.debugDescription)")
        let options = LLVMCreateTargetMachineOptions() as LLVMTargetMachineOptionsRef
        self._rawTargetMachine = LLVMCreateTargetMachineWithOptions(target._rawTarget, triple, options)
        LLVMDisposeTargetMachineOptions(options)
    }
    
    @inlinable
    deinit {
        LLVMDisposeTargetMachine(_rawTargetMachine)
    }
    
    @inlinable
    public func makeDataLayout() -> LLVMDataLayout {
        LLVMDataLayout(_rawDataLayout: LLVMCreateTargetDataLayout(_rawTargetMachine))
    }
}

extension LLVMTargetMachine: Equatable {
    
    @inlinable
    public static func == (lhs: LLVMTargetMachine, rhs: LLVMTargetMachine) -> Bool {
        lhs._rawTargetMachine == rhs._rawTargetMachine
    }
}

extension LLVMTargetMachine: Hashable {
    
    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(_rawTargetMachine)
    }
}

extension LLVMTargetMachine: CustomReflectable {
    
    @inlinable
    public var customMirror: Mirror { Mirror(self, children: [:], displayStyle: .class) }
}
