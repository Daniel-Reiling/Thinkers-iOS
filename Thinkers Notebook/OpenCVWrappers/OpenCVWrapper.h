//
//  OpenCVWrapper.h
//  DocScanningDemo
//
//  Created by Daniel Reiling on 12/11/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface OpenCVWrapper : NSObject

+ (UIImage *)processImageForOptionColor:(UIImage*)inputImage;
+ (UIImage *)processImageForOptionGrayscale:(UIImage*)inputImage;
+ (UIImage *)processImageForOptionBlackAndWhite:(UIImage*)inputImage;
+ (UIImage *)testProcessing:(UIImage *)inputImage :(double)blur :(double)blocksize :(double)constant;

@end

NS_ASSUME_NONNULL_END
