//
//  OpenCVWrapper.m
//  DocScanningDemo
//
//  Created by Daniel Reiling on 12/11/19.
//  Copyright © 2019 Thinkers Manifesto. All rights reserved.
//

#import "OpenCVWrapper.h"
#import <opencv2/opencv.hpp>
#import <UIKit/UIKit.h>

@implementation OpenCVWrapper

+ (UIImage *) processImageForOptionColor:(UIImage*)inputImage {
    
    cv::Mat cvImage = [self cvMatFromUIImage:inputImage];
    
    cv::Mat dilateImage;
    cv::Mat kernal = cv::getStructuringElement(cv::MORPH_RECT, cv::Size((2*2)+1, (2*2)+1));
    cv::dilate(cvImage, dilateImage, kernal);
    
    cv::Mat blurredImage;
    cv::medianBlur(dilateImage, blurredImage, 149);
    
    cv::Mat diffImage1;
    cv::absdiff(blurredImage, cvImage, diffImage1);
    cv::Mat diffImage;
    cv::bitwise_not(diffImage1, diffImage);
    
    cv::Mat normalizedImage;
    cv::normalize(diffImage, normalizedImage, 0, 255, cv::NORM_MINMAX);
    
    cv::Mat truncImage;
    cv::threshold(normalizedImage, truncImage, 250, 255, cv::THRESH_TRUNC);
    
    cv::Mat normalizedImage2;
    cv::normalize(truncImage, normalizedImage2, 0, 255, cv::NORM_MINMAX);
    
    
    cv::Mat finalImage = normalizedImage2;
    
    // Return new image
    UIImage *resultImage = [self UIImageFromCVMat:finalImage];
    return resultImage;
}

+ (UIImage *) processImageForOptionGrayscale:(UIImage*)inputImage {
    
    cv::Mat cvImage = [self cvMatFromUIImage:inputImage];
    
    cv::Mat dilateImage;
    cv::Mat kernal = cv::getStructuringElement(cv::MORPH_RECT, cv::Size((2*2)+1, (2*2)+1));
    cv::dilate(cvImage, dilateImage, kernal);
    
    cv::Mat blurredImage;
    cv::medianBlur(dilateImage, blurredImage, 149);
    
    cv::Mat diffImage1;
    cv::absdiff(blurredImage, cvImage, diffImage1);
    cv::Mat diffImage;
    cv::bitwise_not(diffImage1, diffImage);
    
    cv::Mat normalizedImage;
    cv::normalize(diffImage, normalizedImage, 0, 255, cv::NORM_MINMAX);
    
    cv::Mat truncImage;
    cv::threshold(normalizedImage, truncImage, 250, 255, cv::THRESH_TRUNC);
    
    cv::Mat normalizedImage2;
    cv::normalize(truncImage, normalizedImage2, 0, 255, cv::NORM_MINMAX);
    
    
    cv::Mat finalImage = normalizedImage2;
    
    cv::cvtColor(finalImage, finalImage, cv::COLOR_BGR2GRAY);
    
    // Return new image
    UIImage *resultImage = [self UIImageFromCVMat:finalImage];
    return resultImage;
}

+ (UIImage *) processImageForOptionBlackAndWhite:(UIImage*)inputImage {

    // Convert into cv image
    cv::Mat cvImage = [self cvMatFromUIImage:inputImage];

    // Dilate image
    cv::Mat dilateImage;
    cv::Mat kernal = cv::getStructuringElement(cv::MORPH_RECT, cv::Size((2*2)+1, (2*2)+1));
    cv::dilate(cvImage, dilateImage, kernal);
    
    cv::Mat blurredImage;
    cv::medianBlur(cvImage, blurredImage, 149);
    
    cv::Mat diffImage1;
    cv::absdiff(blurredImage, cvImage, diffImage1);
    cv::Mat diffImage;
    cv::bitwise_not(diffImage1, diffImage);
    
    cv::Mat normalizedImage;
    cv::normalize(diffImage, normalizedImage, 0, 255, cv::NORM_MINMAX);
    
    cv::Mat truncImage;
    cv::threshold(normalizedImage, truncImage, 250, 255, cv::THRESH_TRUNC);
    
    cv::Mat normalizedImage2;
    cv::normalize(truncImage, normalizedImage2, 0, 255, cv::NORM_MINMAX);
    
    cv::Mat grayImage;
    cv::cvtColor(normalizedImage2, grayImage, cv::COLOR_BGR2GRAY);
    
    cv::Mat blurredImage2;
    cv::medianBlur(grayImage, blurredImage2, 1);
    
    cv::Mat thresholdImage;
    cv::adaptiveThreshold(blurredImage2, thresholdImage, 245, cv::ADAPTIVE_THRESH_GAUSSIAN_C, cv::THRESH_BINARY, 41, 2);
    
    cv::Mat finalImage = thresholdImage;
    
    // Return new image
    UIImage *resultImage = [self UIImageFromCVMat:finalImage];
    return resultImage;
}

+ (UIImage *)testProcessing:(UIImage *)inputImage :(double)blur :(double)blocksize :(double)constant {

    cv::Mat cvImage = [self cvMatFromUIImage:inputImage];
    
    cv::Mat dilateImage;
    cv::Mat kernal = cv::getStructuringElement(cv::MORPH_RECT, cv::Size((2*2)+1, (2*2)+1));
    cv::dilate(cvImage, dilateImage, kernal);
    
    cv::Mat blurredImage;
    cv::medianBlur(dilateImage, blurredImage, 149);
    
    cv::Mat diffImage1;
    cv::absdiff(blurredImage, cvImage, diffImage1);
    cv::Mat diffImage;
    cv::bitwise_not(diffImage1, diffImage);
    
    cv::Mat normalizedImage;
    cv::normalize(diffImage, normalizedImage, 0, 255, cv::NORM_MINMAX);
    
    cv::Mat truncImage;
    cv::threshold(normalizedImage, truncImage, 250, 255, cv::THRESH_TRUNC);
    
    cv::Mat normalizedImage2;
    cv::normalize(truncImage, normalizedImage2, 0, 255, cv::NORM_MINMAX);
    
    cv::Mat grayImage;
    cv::cvtColor(normalizedImage2, grayImage, cv::COLOR_BGR2GRAY);
    
    cv::Mat blurredImage2;
    cv::medianBlur(grayImage, blurredImage2, blur);
    
    cv::Mat thresholdImage;
    cv::adaptiveThreshold(blurredImage2, thresholdImage, 245, cv::ADAPTIVE_THRESH_GAUSSIAN_C, cv::THRESH_BINARY, blocksize, constant);
    
    cv::Mat finalImage = thresholdImage;
    
    // Return new image
    UIImage *resultImage = [self UIImageFromCVMat:finalImage];
    return resultImage;
}

+ (cv::Mat) thresholdMatForMat:(cv::Mat)inputMat {
    
    float blur = 3;
    
    cv::AdaptiveThresholdTypes adaptiveType = cv::ADAPTIVE_THRESH_GAUSSIAN_C;
    cv::ThresholdTypes thresholdType = cv::THRESH_BINARY;
    float blockSize = 101;
    float constant = 8;
    
    cv::Mat image = inputMat.clone();
    cv::Mat mask;
    cv::Mat grayImage;
    
    cvtColor(image, grayImage, cv::COLOR_BGR2GRAY);
    medianBlur(grayImage, grayImage, blur);
    adaptiveThreshold(grayImage, mask, 255, adaptiveType, thresholdType, blockSize, constant);
    
    return mask;
}

+ (cv::Mat)cvMatFromUIImage:(UIImage *)image
{
    CGColorSpaceRef colorSpace = CGImageGetColorSpace(image.CGImage);
    CGFloat cols = image.size.width;
    CGFloat rows = image.size.height;
    cv::Mat cvMat(rows, cols, CV_8UC4); // 8 bits per component, 4 channels (color channels + alpha)
    CGContextRef contextRef = CGBitmapContextCreate(cvMat.data,                 // Pointer to  data
                                                    cols,                       // Width of bitmap
                                                    rows,                       // Height of bitmap
                                                    8,                          // Bits per component
                                                    cvMat.step[0],              // Bytes per row
                                                    colorSpace,                 // Colorspace
                                                    kCGImageAlphaNoneSkipLast |
                                                    kCGBitmapByteOrderDefault); // Bitmap info flags
    CGContextDrawImage(contextRef, CGRectMake(0, 0, cols, rows), image.CGImage);
    CGContextRelease(contextRef);
    return cvMat;
}

+ (cv::Mat)cvMatGrayFromUIImage:(UIImage *)image
{
    CGColorSpaceRef colorSpace = CGImageGetColorSpace(image.CGImage);
    CGFloat cols = image.size.width;
    CGFloat rows = image.size.height;
    cv::Mat cvMat(rows, cols, CV_8UC1); // 8 bits per component, 1 channels
    CGContextRef contextRef = CGBitmapContextCreate(cvMat.data,                 // Pointer to data
                                                    cols,                       // Width of bitmap
                                                    rows,                       // Height of bitmap
                                                    8,                          // Bits per component
                                                    cvMat.step[0],              // Bytes per row
                                                    colorSpace,                 // Colorspace
                                                    kCGImageAlphaNoneSkipLast |
                                                    kCGBitmapByteOrderDefault); // Bitmap info flags
    CGContextDrawImage(contextRef, CGRectMake(0, 0, cols, rows), image.CGImage);
    CGContextRelease(contextRef);
    return cvMat;
}

+ (UIImage *)UIImageFromCVMat:(cv::Mat)cvMat
{
    NSData *data = [NSData dataWithBytes:cvMat.data length:cvMat.elemSize()*cvMat.total()];
    CGColorSpaceRef colorSpace;
    if (cvMat.elemSize() == 1) {
        colorSpace = CGColorSpaceCreateDeviceGray();
    } else {
        colorSpace = CGColorSpaceCreateDeviceRGB();
    }
    CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
    // Creating CGImage from cv::Mat
    CGImageRef imageRef = CGImageCreate(cvMat.cols,                                 //width
                                        cvMat.rows,                                 //height
                                        8,                                          //bits per component
                                        8 * cvMat.elemSize(),                       //bits per pixel
                                        cvMat.step[0],                            //bytesPerRow
                                        colorSpace,                                 //colorspace
                                        kCGImageAlphaNone|kCGBitmapByteOrderDefault,// bitmap info
                                        provider,                                   //CGDataProviderRef
                                        NULL,                                       //decode
                                        false,                                      //should interpolate
                                        kCGRenderingIntentDefault                   //intent
                                        );
    // Getting UIImage from CGImage
    UIImage *finalImage = [UIImage imageWithCGImage:imageRef];
    CGImageRelease(imageRef);
    CGDataProviderRelease(provider);
    CGColorSpaceRelease(colorSpace);
    return finalImage;
}

@end
