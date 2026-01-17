//
//  DispatchQueue+Extensions.swift
//  Thinkers Notebook
//
//  Created by Lukasz Dworakowski on 17/07/2020.
//  Copyright © 2020 Thinkers Manifesto. All rights reserved.
//

import Foundation

extension DispatchQueue {
    
    public func asyncDebounce(target: AnyObject, after delay: TimeInterval, execute work: @escaping @convention(block) () -> Void) {
        let identifier = DispatchQueue.debounceIdentifierFor(target)
        if let existingWorkItem = DispatchQueue.workItems.removeValue(forKey: identifier) {
            existingWorkItem.cancel()
            print("Debounce work item: \(identifier)")
        }
        let workItem = DispatchWorkItem {
            DispatchQueue.workItems.removeValue(forKey: identifier)
            
            for ptr in DispatchQueue.weakTargets.allObjects {
                if identifier == DispatchQueue.debounceIdentifierFor(ptr as AnyObject) {
                    work()
                    print("Ran work item: \(identifier)")
                    break
                }
            }
        }
        
        DispatchQueue.workItems[identifier] = workItem
        DispatchQueue.weakTargets.addPointer(Unmanaged.passUnretained(target).toOpaque())
        
        asyncAfter(deadline: .now() + delay, execute: workItem)
    }
    
}

private extension DispatchQueue {
    static var workItems = [AnyHashable: DispatchWorkItem]()
    static var weakTargets = NSPointerArray.weakObjects()
    static func debounceIdentifierFor(_ object: AnyObject) -> String {
        return "\(Unmanaged.passUnretained(object).toOpaque())." + String(describing: object)
    }
}
